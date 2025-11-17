//
//  AppLimitsView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct AppLimitsView: View {
    let child: Child
    @StateObject private var viewModel: AppLimitsViewModel
    @State private var showingAddLimit = false

    init(child: Child) {
        self.child = child
        self._viewModel = StateObject(wrappedValue: AppLimitsViewModel(child: child))
    }

    var body: some View {
        List {
            Section {
                ForEach(viewModel.limits) { limit in
                    AppLimitRow(limit: limit) {
                        Task {
                            await viewModel.toggleLimit(limit)
                        }
                    } onDelete: {
                        Task {
                            await viewModel.deleteLimit(limit)
                        }
                    }
                }
            } header: {
                Text("Active Limits")
            }

            Section {
                Button {
                    showingAddLimit = true
                } label: {
                    Label("Add Limit", systemImage: "plus.circle.fill")
                }
            }
        }
        .navigationTitle("App Limits")
        .task {
            await viewModel.loadLimits()
        }
        .sheet(isPresented: $showingAddLimit) {
            AddAppLimitView(child: child, viewModel: viewModel)
        }
    }
}

struct AppLimitRow: View {
    let limit: AppTimeLimit
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let bundleId = limit.bundleId {
                    Text(bundleId.components(separatedBy: ".").last ?? bundleId)
                        .font(.headline)
                } else if let category = limit.category {
                    Text(category.displayName)
                        .font(.headline)
                }

                HStack {
                    Text(limit.duration.formattedDuration)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("•")
                        .foregroundColor(.secondary)

                    Text(limit.limitType.rawValue.capitalized)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Toggle("", isOn: .constant(limit.isEnabled))
                .labelsHidden()
                .onChange(of: limit.isEnabled) { _ in
                    onToggle()
                }
        }
        .swipeActions {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct AddAppLimitView: View {
    let child: Child
    @ObservedObject var viewModel: AppLimitsViewModel
    @Environment(\.dismiss) var dismiss

    @State private var selectedCategory: AppCategory = .games
    @State private var duration: TimeInterval = 3600
    @State private var limitType: LimitType = .daily
    @State private var selectedDays: Set<Weekday> = Set(Weekday.allCases)

    var body: some View {
        NavigationView {
            Form {
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(AppCategory.allCases, id: \.self) { category in
                            Text(category.displayName)
                                .tag(category)
                        }
                    }
                }

                Section("Limit") {
                    Picker("Type", selection: $limitType) {
                        Text("Daily").tag(LimitType.daily)
                        Text("Weekly").tag(LimitType.weekly)
                    }
                    .pickerStyle(.segmented)

                    Picker("Duration", selection: $duration) {
                        Text("30 min").tag(TimeInterval(1800))
                        Text("1 hour").tag(TimeInterval(3600))
                        Text("2 hours").tag(TimeInterval(7200))
                        Text("3 hours").tag(TimeInterval(10800))
                        Text("4 hours").tag(TimeInterval(14400))
                    }
                }

                Section("Schedule") {
                    ForEach(Weekday.allCases, id: \.self) { day in
                        Toggle(day.displayName, isOn: Binding(
                            get: { selectedDays.contains(day) },
                            set: { isSelected in
                                if isSelected {
                                    selectedDays.insert(day)
                                } else {
                                    selectedDays.remove(day)
                                }
                            }
                        ))
                    }
                }
            }
            .navigationTitle("Add Limit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        Task {
                            await addLimit()
                        }
                    }
                }
            }
        }
    }

    private func addLimit() async {
        let schedule = LimitSchedule(days: selectedDays)
        let limit = AppTimeLimit(
            childId: child.id,
            category: selectedCategory,
            limitType: limitType,
            duration: duration,
            schedule: schedule
        )

        await viewModel.addLimit(limit)
        dismiss()
    }
}

struct DowntimeView: View {
    let child: Child
    @State private var schedules: [DowntimeSchedule] = []

    var body: some View {
        List {
            Section {
                ForEach(schedules) { schedule in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(schedule.name)
                                .font(.headline)
                            Spacer()
                            Toggle("", isOn: .constant(schedule.isEnabled))
                        }

                        Text("\(schedule.startTime) - \(schedule.endTime)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text(schedule.days.map { $0.shortName }.joined(separator: ", "))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section {
                Button {
                    // Add downtime
                } label: {
                    Label("Add Downtime Schedule", systemImage: "plus.circle.fill")
                }
            }
        }
        .navigationTitle("Downtime")
    }
}

@MainActor
class AppLimitsViewModel: ObservableObject {
    @Published var limits: [AppTimeLimit] = []
    @Published var isLoading = false
    @Published var error: String?

    private let child: Child
    private let apiClient = APIClient.shared

    init(child: Child) {
        self.child = child
    }

    func loadLimits() async {
        isLoading = true

        do {
            limits = try await apiClient.getAppLimits(childId: child.id)
            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    func addLimit(_ limit: AppTimeLimit) async {
        do {
            let created = try await apiClient.createAppLimit(limit)
            limits.append(created)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func toggleLimit(_ limit: AppTimeLimit) async {
        var updated = limit
        updated = AppTimeLimit(
            id: limit.id,
            childId: limit.childId,
            bundleId: limit.bundleId,
            category: limit.category,
            limitType: limit.limitType,
            duration: limit.duration,
            schedule: limit.schedule,
            isEnabled: !limit.isEnabled
        )

        do {
            let result = try await apiClient.updateAppLimit(updated)
            if let index = limits.firstIndex(where: { $0.id == limit.id }) {
                limits[index] = result
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteLimit(_ limit: AppTimeLimit) async {
        do {
            try await apiClient.deleteAppLimit(id: limit.id)
            limits.removeAll { $0.id == limit.id }
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    NavigationView {
        AppLimitsView(child: Child(
            id: "1",
            userId: "1",
            familyId: "1",
            name: "Emma",
            age: 12
        ))
    }
}
