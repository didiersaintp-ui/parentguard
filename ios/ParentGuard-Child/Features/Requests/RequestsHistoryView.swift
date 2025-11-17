//
//  RequestsHistoryView.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct RequestsHistoryView: View {
    @StateObject private var viewModel = RequestsHistoryViewModel()
    @State private var showingNewRequest = false

    var body: some View {
        NavigationView {
            Group {
                if viewModel.requests.isEmpty {
                    EmptyStateView(
                        icon: "hand.raised.fill",
                        title: "No Requests",
                        message: "You haven't made any requests yet"
                    )
                } else {
                    List {
                        ForEach(viewModel.requests) { request in
                            RequestHistoryRow(request: request)
                        }
                    }
                }
            }
            .navigationTitle("My Requests")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewRequest = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .refreshable {
                await viewModel.loadRequests()
            }
            .task {
                await viewModel.loadRequests()
            }
            .sheet(isPresented: $showingNewRequest) {
                NewRequestView()
            }
        }
    }
}

struct RequestHistoryRow: View {
    let request: ChildRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(request.requestType.displayName, systemImage: request.requestType.icon)
                    .font(.headline)

                Spacer()

                StatusBadge(status: request.status)
            }

            if let message = request.message {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            HStack {
                Text(request.createdAt.relativeTimeString)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if let response = request.parentResponse {
                    Text("•")
                        .foregroundColor(.secondary)

                    if let responseMsg = response.message {
                        Text(responseMsg)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct StatusBadge: View {
    let status: RequestStatus

    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(status.color).opacity(0.2))
            .foregroundColor(Color(status.color))
            .cornerRadius(8)
    }
}

struct NewRequestView: View {
    @Environment(\.dismiss) var dismiss
    @State private var requestType: RequestType = .moreTime
    @State private var message = ""
    @State private var requestedDuration: TimeInterval = 1800
    @State private var isSubmitting = false

    var body: some View {
        NavigationView {
            Form {
                Section("Request Type") {
                    Picker("Type", selection: $requestType) {
                        Text("More Time").tag(RequestType.moreTime)
                        Text("General").tag(RequestType.general)
                    }
                    .pickerStyle(.segmented)
                }

                if requestType == .moreTime {
                    Section("Duration") {
                        Picker("How much time?", selection: $requestedDuration) {
                            Text("15 minutes").tag(TimeInterval(900))
                            Text("30 minutes").tag(TimeInterval(1800))
                            Text("1 hour").tag(TimeInterval(3600))
                            Text("2 hours").tag(TimeInterval(7200))
                        }
                    }
                }

                Section("Message") {
                    TextField("Why do you need this? (optional)", text: $message, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        Task {
                            await submitRequest()
                        }
                    }
                    .disabled(isSubmitting)
                }
            }
        }
    }

    private func submitRequest() async {
        isSubmitting = true

        guard let childId = DeviceManager.shared.childId,
              let childName = DeviceManager.shared.childName else {
            isSubmitting = false
            return
        }

        let metadata = RequestMetadata(
            requestedDuration: requestType == .moreTime ? requestedDuration : nil
        )

        let request = ChildRequest(
            childId: childId,
            childName: childName,
            requestType: requestType,
            message: message.isEmpty ? nil : message,
            metadata: metadata
        )

        do {
            _ = try await APIClient.shared.createRequest(request)
            dismiss()
        } catch {
            // Handle error
        }

        isSubmitting = false
    }
}

@MainActor
class RequestsHistoryViewModel: ObservableObject {
    @Published var requests: [ChildRequest] = []

    private let apiClient = APIClient.shared

    func loadRequests() async {
        guard let childId = DeviceManager.shared.childId else { return }

        do {
            requests = try await apiClient.getRequests(childId: childId)
        } catch {
            print("Failed to load requests: \(error)")
        }
    }
}

#Preview {
    RequestsHistoryView()
}
