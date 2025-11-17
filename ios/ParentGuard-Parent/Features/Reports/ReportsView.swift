//
//  ReportsView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI
import Charts

struct ReportsView: View {
    @StateObject private var viewModel = ReportsViewModel()
    @State private var selectedChild: Child?
    @State private var selectedPeriod: ReportType = .weekly

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Child Selector
                    if !viewModel.children.isEmpty {
                        childSelector
                    }

                    // Period Selector
                    periodSelector

                    // Report Content
                    if let report = viewModel.currentReport {
                        reportContent(report)
                    } else if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else {
                        EmptyStateView(
                            icon: "chart.bar.fill",
                            title: "No Report Data",
                            message: "Select a child and period to view report"
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Reports")
            .task {
                await viewModel.loadChildren()
            }
        }
    }

    private var childSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.children) { child in
                    Button {
                        selectedChild = child
                        Task {
                            await viewModel.generateReport(
                                for: child,
                                period: selectedPeriod
                            )
                        }
                    } label: {
                        VStack {
                            Circle()
                                .fill(selectedChild?.id == child.id ? Color.blue : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 50)
                                .overlay {
                                    Text(child.name.prefix(1))
                                        .foregroundColor(.white)
                                }

                            Text(child.name)
                                .font(.caption)
                                .foregroundColor(.primary)
                        }
                    }
                }
            }
        }
    }

    private var periodSelector: some View {
        Picker("Period", selection: $selectedPeriod) {
            Text("Daily").tag(ReportType.daily)
            Text("Weekly").tag(ReportType.weekly)
            Text("Monthly").tag(ReportType.monthly)
        }
        .pickerStyle(.segmented)
        .onChange(of: selectedPeriod) { _ in
            if let child = selectedChild {
                Task {
                    await viewModel.generateReport(for: child, period: selectedPeriod)
                }
            }
        }
    }

    @ViewBuilder
    private func reportContent(_ report: ActivityReport) -> some View {
        VStack(spacing: 20) {
            // Summary Cards
            summarySection(report.summary)

            // Daily Breakdown Chart
            dailyBreakdownChart(report.details.dailyBreakdown)

            // App Usage
            appUsageSection(report.details.appBreakdown)

            // Category Breakdown
            categorySection(report.details.categoryBreakdown)

            // Export Button
            Button {
                exportReport(report)
            } label: {
                Label("Export Report", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
    }

    private func summarySection(_ summary: ReportSummary) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            SummaryCard(
                title: "Total Time",
                value: summary.totalScreenTime.formattedDuration,
                icon: "clock.fill",
                color: .blue
            )

            SummaryCard(
                title: "Daily Avg",
                value: summary.averageDailyScreenTime.formattedDuration,
                icon: "chart.line.uptrend.xyaxis",
                color: .green
            )

            SummaryCard(
                title: "Pickups",
                value: "\(summary.totalPickups)",
                icon: "hand.tap.fill",
                color: .orange
            )

            if let comparison = summary.comparisonPercentage {
                SummaryCard(
                    title: "vs Last Period",
                    value: String(format: "%+.1f%%", comparison),
                    icon: comparison > 0 ? "arrow.up" : "arrow.down",
                    color: comparison > 0 ? .red : .green
                )
            }
        }
    }

    private func dailyBreakdownChart(_ breakdown: [DailyUsage]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Daily Screen Time")
                .font(.headline)

            Chart(breakdown) { item in
                BarMark(
                    x: .value("Date", item.date, unit: .day),
                    y: .value("Hours", item.screenTime.hours)
                )
                .foregroundStyle(Color.blue.gradient)
            }
            .frame(height: 200)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func appUsageSection(_ apps: [AppUsage]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Apps")
                .font(.headline)

            ForEach(apps.prefix(10)) { app in
                HStack {
                    Circle()
                        .fill(Color(app.category.color).opacity(0.3))
                        .frame(width: 32, height: 32)
                        .overlay {
                            Image(systemName: app.category.icon)
                                .font(.caption)
                                .foregroundColor(Color(app.category.color))
                        }

                    Text(app.appName)
                        .font(.subheadline)

                    Spacer()

                    Text(app.duration.formattedDuration)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func categorySection(_ categories: [CategoryUsage]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categories")
                .font(.headline)

            ForEach(categories) { category in
                HStack {
                    Label(category.category.displayName, systemImage: category.category.icon)
                        .foregroundColor(Color(category.category.color))

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(category.duration.formattedDuration)
                            .fontWeight(.semibold)

                        Text("\(category.appCount) apps")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func exportReport(_ report: ActivityReport) {
        // TODO: Implement PDF/CSV export
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

@MainActor
class ReportsViewModel: ObservableObject {
    @Published var children: [Child] = []
    @Published var currentReport: ActivityReport?
    @Published var isLoading = false

    private let apiClient = APIClient.shared

    func loadChildren() async {
        do {
            children = try await apiClient.getChildren()
        } catch {
            // Handle error
        }
    }

    func generateReport(for child: Child, period: ReportType) async {
        isLoading = true

        let (startDate, endDate) = dateRange(for: period)

        do {
            currentReport = try await apiClient.generateReport(
                childId: child.id,
                type: period,
                startDate: startDate,
                endDate: endDate
            )
            isLoading = false
        } catch {
            isLoading = false
        }
    }

    private func dateRange(for period: ReportType) -> (Date, Date) {
        let now = Date()
        switch period {
        case .daily:
            return (now.startOfDay, now.endOfDay)
        case .weekly:
            return (now.startOfWeek, now.endOfWeek)
        case .monthly:
            return (now.startOfMonth, now.endOfMonth)
        case .custom:
            return (now.startOfWeek, now.endOfWeek)
        }
    }
}

#Preview {
    ReportsView()
}
