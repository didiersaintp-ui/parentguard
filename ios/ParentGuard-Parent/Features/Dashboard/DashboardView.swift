//
//  DashboardView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI
import Charts

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @EnvironmentObject var appState: AppState
    @State private var selectedPeriod: TimePeriod = .today

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerSection

                    // Alerts Section
                    if !viewModel.recentAlerts.isEmpty {
                        alertsSection
                    }

                    // Children Cards
                    childrenSection

                    // Weekly Trends
                    weeklyTrendsSection
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .refreshable {
                await viewModel.loadData()
            }
            .task {
                await viewModel.loadData()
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

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Family Overview")
                .font(.title2)
                .fontWeight(.bold)

            Text("\(viewModel.children.count) \(viewModel.children.count == 1 ? "child" : "children") monitored")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var alertsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Alerts")
                .font(.headline)

            ForEach(viewModel.recentAlerts.prefix(3)) { alert in
                AlertCard(alert: alert) {
                    Task {
                        await viewModel.acknowledgeAlert(alert)
                    }
                }
            }
        }
    }

    private var childrenSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Children")
                .font(.headline)

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if viewModel.children.isEmpty {
                EmptyStateView(
                    icon: "person.2.fill",
                    title: "No Children Added",
                    message: "Add a child profile to get started"
                )
            } else {
                ForEach(viewModel.children) { child in
                    NavigationLink {
                        ChildDetailView(child: child)
                    } label: {
                        ChildDashboardCard(
                            child: child,
                            usage: viewModel.todayUsage[child.id]
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }

    private var weeklyTrendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Trends")
                .font(.headline)

            // TODO: Implement weekly trends chart
            Text("Chart coming soon")
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }
}

struct ChildDashboardCard: View {
    let child: Child
    let usage: ScreenTimeUsage?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // Avatar
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay {
                        Text(child.name.prefix(1))
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(child.name)
                            .font(.headline)

                        if child.isOnline {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                        }
                    }

                    Text("\(child.age) years old")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }

            Divider()

            // Today's Stats
            HStack(spacing: 20) {
                StatItem(
                    icon: "clock.fill",
                    label: "Screen Time",
                    value: usage?.totalScreenTime.formattedDuration ?? "N/A",
                    color: .blue
                )

                StatItem(
                    icon: "app.fill",
                    label: "Most Used",
                    value: usage?.appUsages.first?.appName ?? "N/A",
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct StatItem: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
        }
    }
}

struct AlertCard: View {
    let alert: Alert
    let onAcknowledge: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: alert.type.icon)
                .font(.title2)
                .foregroundColor(Color(alert.severity.color))
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(alert.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(alert.message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                Text(alert.timestamp.relativeTimeString)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button(action: onAcknowledge) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

enum TimePeriod: String, CaseIterable {
    case today = "Today"
    case week = "Week"
    case month = "Month"
}

#Preview {
    DashboardView()
        .environmentObject(AppState.shared)
}
