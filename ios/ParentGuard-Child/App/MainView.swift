//
//  MainView.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject var deviceManager: DeviceManager
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            BrowserView()
                .tabItem {
                    Label("Browser", systemImage: "safari.fill")
                }
                .tag(1)

            RequestsHistoryView()
                .tabItem {
                    Label("Requests", systemImage: "hand.raised.fill")
                }
                .tag(2)

            ChildSettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .accentColor(.blue)
    }
}

struct HomeView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @EnvironmentObject var deviceManager: DeviceManager
    @State private var todayUsage: TimeInterval = 0
    @State private var remainingTime: TimeInterval? = nil
    @State private var showingSOSAlert = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Welcome Header
                    headerSection

                    // Today's Usage
                    usageCard

                    // Quick Actions
                    quickActionsSection

                    // Status
                    statusSection
                }
                .padding()
            }
            .navigationTitle("ParentGuard")
            .refreshable {
                await loadData()
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            if let name = deviceManager.childName {
                Text("Hi, \(name)!")
                    .font(.title)
                    .fontWeight(.bold)
            }

            Text("Stay safe and balanced today")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var usageCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "clock.fill")
                    .font(.title)
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Screen Time")
                        .font(.headline)

                    Text(todayUsage.formattedDuration)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }

                Spacer()
            }

            if let remaining = remainingTime {
                Divider()

                HStack {
                    Text("Remaining Time")
                        .foregroundColor(.secondary)

                    Spacer()

                    Text(remaining.formattedDuration)
                        .fontWeight(.semibold)
                        .foregroundColor(remaining < 900 ? .red : .green) // 15 min warning
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionCard(
                    icon: "clock.badge.plus",
                    title: "Request More Time",
                    color: .blue
                ) {
                    // Request more time
                }

                QuickActionCard(
                    icon: "exclamationmark.triangle.fill",
                    title: "SOS Alert",
                    color: .red
                ) {
                    showingSOSAlert = true
                }
            }
        }
        .alert("Send SOS Alert", isPresented: $showingSOSAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Send", role: .destructive) {
                sendSOSAlert()
            }
        } message: {
            Text("This will immediately notify your parent of your current location. Only use in emergencies.")
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Protection Status")
                .font(.headline)

            StatusRow(
                icon: "shield.checkered",
                title: "Screen Time Monitoring",
                status: screenTimeManager.isAuthorized ? "Active" : "Inactive",
                color: screenTimeManager.isAuthorized ? .green : .red
            )

            StatusRow(
                icon: "safari.fill",
                title: "Safe Browsing",
                status: "Active",
                color: .green
            )

            StatusRow(
                icon: "location.fill",
                title: "Location Sharing",
                status: "Active",
                color: .green
            )
        }
    }

    private func loadData() async {
        // Load usage data
    }

    private func sendSOSAlert() {
        Task {
            // Send SOS alert with location
            if let childId = deviceManager.childId,
               let deviceId = deviceManager.deviceId {

                // Get current location
                let location = LocationData(
                    childId: childId,
                    deviceId: deviceId,
                    latitude: 0, // Would get from LocationManager
                    longitude: 0
                )

                let alert = SOSAlert(
                    childId: childId,
                    childName: deviceManager.childName ?? "Child",
                    location: location
                )

                try? await APIClient.shared.submitSOSAlert(alert)
            }
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(color)

                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct StatusRow: View {
    let icon: String
    let title: String
    let status: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)

            Text(title)
                .font(.subheadline)

            Spacer()

            Text(status)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    MainView()
        .environmentObject(DeviceManager.shared)
        .environmentObject(ScreenTimeManager.shared)
}
