//
//  RequestsView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct RequestsView: View {
    @StateObject private var viewModel = RequestsViewModel()
    @State private var selectedFilter: RequestFilter = .pending

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter Picker
                filterPicker

                // Request List
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredRequests.isEmpty {
                    EmptyStateView(
                        icon: "tray",
                        title: "No Requests",
                        message: selectedFilter == .pending
                            ? "No pending requests at the moment"
                            : "No \(selectedFilter.rawValue) requests"
                    )
                } else {
                    List {
                        ForEach(filteredRequests) { request in
                            RequestRow(request: request, viewModel: viewModel)
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        Task {
                                            await viewModel.approveRequest(request)
                                        }
                                    } label: {
                                        Label("Approve", systemImage: "checkmark")
                                    }
                                    .tint(.green)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button {
                                        Task {
                                            await viewModel.rejectRequest(request)
                                        }
                                    } label: {
                                        Label("Reject", systemImage: "xmark")
                                    }
                                    .tint(.red)
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Requests")
            .refreshable {
                await viewModel.loadRequests()
            }
            .task {
                await viewModel.loadRequests()
            }
            .alert("Error", isPresented: .constant(viewModel.error != nil)) {
                Button("OK") {
                    viewModel.error = nil
                }
            } message: {
                Text(viewModel.error ?? "")
            }
        }
    }

    private var filterPicker: some View {
        Picker("Filter", selection: $selectedFilter) {
            ForEach(RequestFilter.allCases, id: \.self) { filter in
                Text(filter.rawValue.capitalized)
                    .tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .padding()
    }

    private var filteredRequests: [ChildRequest] {
        switch selectedFilter {
        case .pending:
            return viewModel.requests.filter { $0.status == .pending }
        case .approved:
            return viewModel.requests.filter { $0.status == .approved }
        case .rejected:
            return viewModel.requests.filter { $0.status == .rejected }
        }
    }
}

struct RequestRow: View {
    let request: ChildRequest
    @ObservedObject var viewModel: RequestsViewModel
    @State private var showingDetail = false

    var body: some View {
        Button {
            showingDetail = true
        } label: {
            HStack(spacing: 12) {
                // Icon
                Circle()
                    .fill(Color(request.status.color).opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay {
                        Image(systemName: request.requestType.icon)
                            .foregroundColor(Color(request.status.color))
                    }

                // Content
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(request.childName)
                            .font(.headline)

                        Spacer()

                        Text(request.createdAt.relativeTimeString)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Text(request.requestType.displayName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    if let metadata = requestMetadataText {
                        Text(metadata)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }

                    if let message = request.message {
                        Text(message)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }

                if request.status == .pending {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingDetail) {
            RequestDetailView(request: request, viewModel: viewModel)
        }
    }

    private var requestMetadataText: String? {
        let metadata = request.metadata
        switch request.requestType {
        case .moreTime:
            if let duration = metadata.requestedDuration {
                return "Requesting \(duration.formattedDuration)"
            }
        case .appUnlock:
            return metadata.appName
        case .urlAccess:
            return metadata.url
        default:
            break
        }
        return nil
    }
}

struct RequestDetailView: View {
    let request: ChildRequest
    @ObservedObject var viewModel: RequestsViewModel
    @Environment(\.dismiss) var dismiss
    @State private var responseMessage = ""
    @State private var grantedDuration: TimeInterval = 1800 // 30 minutes default

    var body: some View {
        NavigationView {
            Form {
                Section("Request Details") {
                    LabeledContent("From", value: request.childName)
                    LabeledContent("Type", value: request.requestType.displayName)
                    LabeledContent("Time", value: request.createdAt.fullString)
                    LabeledContent("Status", value: request.status.displayName)

                    if let message = request.message {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Message")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(message)
                        }
                    }
                }

                Section("Request Info") {
                    if let appName = request.metadata.appName {
                        LabeledContent("App", value: appName)
                    }
                    if let url = request.metadata.url {
                        LabeledContent("URL", value: url)
                    }
                    if let requestedDuration = request.metadata.requestedDuration {
                        LabeledContent("Requested Time", value: requestedDuration.formattedDuration)
                    }
                    if let currentUsage = request.metadata.currentUsage {
                        LabeledContent("Current Usage", value: currentUsage.formattedDuration)
                    }
                    if let limit = request.metadata.limitAmount {
                        LabeledContent("Current Limit", value: limit.formattedDuration)
                    }
                }

                if request.status == .pending {
                    Section("Your Response") {
                        TextField("Optional message", text: $responseMessage, axis: .vertical)
                            .lineLimit(3...6)

                        if request.requestType == .moreTime {
                            Picker("Grant Duration", selection: $grantedDuration) {
                                Text("15 minutes").tag(TimeInterval(900))
                                Text("30 minutes").tag(TimeInterval(1800))
                                Text("1 hour").tag(TimeInterval(3600))
                                Text("2 hours").tag(TimeInterval(7200))
                            }
                        }
                    }

                    Section {
                        Button {
                            Task {
                                await approve()
                            }
                        } label: {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                Text("Approve")
                                Spacer()
                            }
                            .foregroundColor(.white)
                        }
                        .listRowBackground(Color.green)

                        Button {
                            Task {
                                await reject()
                            }
                        } label: {
                            HStack {
                                Spacer()
                                Image(systemName: "xmark.circle.fill")
                                Text("Reject")
                                Spacer()
                            }
                            .foregroundColor(.white)
                        }
                        .listRowBackground(Color.red)
                    }
                }
            }
            .navigationTitle("Request Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func approve() async {
        let response = ParentResponse(
            approved: true,
            message: responseMessage.isEmpty ? nil : responseMessage,
            grantedDuration: request.requestType == .moreTime ? grantedDuration : nil
        )
        await viewModel.respondToRequest(request, response: response)
        dismiss()
    }

    private func reject() async {
        let response = ParentResponse(
            approved: false,
            message: responseMessage.isEmpty ? nil : responseMessage
        )
        await viewModel.respondToRequest(request, response: response)
        dismiss()
    }
}

enum RequestFilter: String, CaseIterable {
    case pending
    case approved
    case rejected
}

@MainActor
class RequestsViewModel: ObservableObject {
    @Published var requests: [ChildRequest] = []
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared
    private var webSocketTask: Task<Void, Never>?

    init() {
        setupWebSocketListener()
    }

    func loadRequests() async {
        isLoading = true
        error = nil

        do {
            requests = try await apiClient.getRequests()
            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    func approveRequest(_ request: ChildRequest) async {
        let response = ParentResponse(approved: true)
        await respondToRequest(request, response: response)
    }

    func rejectRequest(_ request: ChildRequest) async {
        let response = ParentResponse(approved: false)
        await respondToRequest(request, response: response)
    }

    func respondToRequest(_ request: ChildRequest, response: ParentResponse) async {
        do {
            let updated = try await apiClient.respondToRequest(id: request.id, response: response)

            if let index = requests.firstIndex(where: { $0.id == request.id }) {
                requests[index] = updated
            }

            // Update unread count
            updateUnreadCount()
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func setupWebSocketListener() {
        webSocketTask = Task {
            for await message in await WebSocketClient.shared.messages.values {
                if message.type == .newRequest,
                   case .request(let request) = message.payload {
                    requests.insert(request, at: 0)
                    updateUnreadCount()
                }
            }
        }
    }

    private func updateUnreadCount() {
        let count = requests.filter { $0.status == .pending }.count
        AppState.shared.unreadRequestCount = count
    }

    deinit {
        webSocketTask?.cancel()
    }
}

#Preview {
    RequestsView()
}
