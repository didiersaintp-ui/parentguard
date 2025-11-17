//
//  ChildDetailView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct ChildDetailView: View {
    let child: Child
    @StateObject private var viewModel: ChildDetailViewModel

    init(child: Child) {
        self.child = child
        self._viewModel = StateObject(wrappedValue: ChildDetailViewModel(child: child))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Quick Actions
                quickActionsSection

                // Today's Activity
                todayActivitySection

                // App Usage
                appUsageSection

                // Recent Alerts
                if !viewModel.recentAlerts.isEmpty {
                    recentAlertsSection
                }
            }
            .padding()
        }
        .navigationTitle(child.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    NavigationLink("App Limits") {
                        AppLimitsView(child: child)
                    }
                    NavigationLink("Content Filters") {
                        ContentFilterView(child: child)
                    }
                    NavigationLink("Downtime") {
                        DowntimeView(child: child)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .task {
            await viewModel.loadData()
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 100, height: 100)
                .overlay {
                    Text(child.name.prefix(1))
                        .font(.system(size: 48))
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }

            VStack(spacing: 8) {
                HStack {
                    Text(child.name)
                        .font(.title2)
                        .fontWeight(.bold)

                    if child.isOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 10, height: 10)
                    }
                }

                Text("\(child.age) years old")
                    .foregroundColor(.secondary)

                if let lastSeen = child.lastSeen, !child.isOnline {
                    Text("Last seen \(lastSeen.relativeTimeString)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionButton(
                    icon: "location.fill",
                    title: "View Location",
                    color: .blue
                ) {
                    // Navigate to location
                }

                QuickActionButton(
                    icon: "message.fill",
                    title: "Send Message",
                    color: .green
                ) {
                    // Send message
                }

                QuickActionButton(
                    icon: "pause.circle.fill",
                    title: "Pause Limits",
                    color: .orange
                ) {
                    // Pause limits
                }

                QuickActionButton(
                    icon: "chart.bar.fill",
                    title: "View Report",
                    color: .purple
                ) {
                    // View report
                }
            }
        }
    }

    private var todayActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Activity")
                .font(.headline)

            if let usage = viewModel.todayUsage {
                VStack(spacing: 16) {
                    StatRow(
                        icon: "clock.fill",
                        label: "Total Screen Time",
                        value: usage.totalScreenTime.formattedDuration,
                        color: .blue
                    )

                    StatRow(
                        icon: "hand.tap.fill",
                        label: "Pickups",
                        value: "\(usage.pickupCount)",
                        color: .orange
                    )

                    StatRow(
                        icon: "bell.fill",
                        label: "Notifications",
                        value: "\(usage.notificationCount)",
                        color: .red
                    )
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                Text("No data available")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
    }

    private var appUsageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Apps")
                .font(.headline)

            if let apps = viewModel.todayUsage?.appUsages.prefix(5) {
                ForEach(Array(apps)) { app in
                    AppUsageRow(usage: app)
                }
            } else {
                Text("No app usage data")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
    }

    private var recentAlertsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Alerts")
                .font(.headline)

            ForEach(viewModel.recentAlerts.prefix(3)) { alert in
                AlertCard(alert: alert) {
                    // Acknowledge
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)

                Text(title)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)

            Text(label)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.semibold)
        }
    }
}

struct AppUsageRow: View {
    let usage: AppUsage

    var body: some View {
        HStack {
            Circle()
                .fill(Color(usage.category.color).opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: usage.category.icon)
                        .foregroundColor(Color(usage.category.color))
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(usage.appName)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(usage.category.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(usage.duration.formattedDuration)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.vertical, 8)
    }
}

@MainActor
class ChildDetailViewModel: ObservableObject {
    @Published var todayUsage: ScreenTimeUsage?
    @Published var recentAlerts: [Alert] = []
    @Published var isLoading = false

    private let child: Child
    private let apiClient = APIClient.shared

    init(child: Child) {
        self.child = child
    }

    func loadData() async {
        isLoading = true

        do {
            let today = Date()
            async let usageTask = apiClient.getScreenTimeUsage(
                childId: child.id,
                startDate: today.startOfDay,
                endDate: today.endOfDay
            )
            async let alertsTask = apiClient.getAlerts(childId: child.id, isRead: false)

            todayUsage = try await usageTask.first
            recentAlerts = try await alertsTask

            isLoading = false
        } catch {
            isLoading = false
        }
    }
}

#Preview {
    NavigationView {
        ChildDetailView(child: Child(
            id: "1",
            userId: "1",
            familyId: "1",
            name: "Emma",
            age: 12
        ))
    }
}
