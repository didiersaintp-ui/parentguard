//
//  SettingsView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingLogoutAlert = false

    var body: some View {
        NavigationView {
            List {
                // Profile Section
                Section {
                    if let user = authManager.currentUser {
                        HStack {
                            Circle()
                                .fill(Color.blue.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .overlay {
                                    Text(user.name.prefix(1))
                                        .font(.title)
                                        .foregroundColor(.blue)
                                }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name)
                                    .font(.headline)

                                Text(user.email)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }

                // Family Management
                Section("Family") {
                    NavigationLink {
                        FamilyManagementView()
                    } label: {
                        Label("Manage Children", systemImage: "person.2.fill")
                    }

                    NavigationLink {
                        Text("Manage Devices")
                    } label: {
                        Label("Devices", systemImage: "iphone")
                    }
                }

                // Notifications
                Section("Notifications") {
                    NavigationLink {
                        NotificationSettingsView()
                    } label: {
                        Label("Notification Preferences", systemImage: "bell.fill")
                    }
                }

                // Subscription
                Section("Subscription") {
                    NavigationLink {
                        SubscriptionView()
                    } label: {
                        Label("Manage Subscription", systemImage: "creditcard.fill")
                    }
                }

                // Support
                Section("Support") {
                    Link(destination: URL(string: "https://parentguard.app/help")!) {
                        Label("Help Center", systemImage: "questionmark.circle.fill")
                    }

                    Link(destination: URL(string: "https://parentguard.app/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }

                    Link(destination: URL(string: "https://parentguard.app/terms")!) {
                        Label("Terms of Service", systemImage: "doc.text.fill")
                    }
                }

                // About
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0 (1)")
                            .foregroundColor(.secondary)
                    }
                }

                // Logout
                Section {
                    Button(role: .destructive) {
                        showingLogoutAlert = true
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Settings")
        }
        .alert("Sign Out", isPresented: $showingLogoutAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Sign Out", role: .destructive) {
                Task {
                    await authManager.logout()
                }
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
}

struct FamilyManagementView: View {
    @StateObject private var viewModel = FamilyManagementViewModel()
    @State private var showingAddChild = false

    var body: some View {
        List {
            ForEach(viewModel.children) { child in
                NavigationLink {
                    EditChildView(child: child)
                } label: {
                    HStack {
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 50, height: 50)
                            .overlay {
                                Text(child.name.prefix(1))
                                    .font(.title3)
                                    .foregroundColor(.blue)
                            }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(child.name)
                                .font(.headline)

                            Text("\(child.age) years old")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if child.isOnline {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 10, height: 10)
                        }
                    }
                }
            }
            .onDelete { indexSet in
                Task {
                    await viewModel.deleteChildren(at: indexSet)
                }
            }
        }
        .navigationTitle("Manage Children")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddChild = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .task {
            await viewModel.loadChildren()
        }
        .sheet(isPresented: $showingAddChild) {
            AddChildView()
        }
    }
}

struct EditChildView: View {
    let child: Child
    @State private var name: String
    @State private var age: Int

    init(child: Child) {
        self.child = child
        self._name = State(initialValue: child.name)
        self._age = State(initialValue: child.age)
    }

    var body: some View {
        Form {
            Section("Profile") {
                TextField("Name", text: $name)

                Stepper("Age: \(age)", value: $age, in: 1...18)
            }
        }
        .navigationTitle("Edit Child")
    }
}

struct AddChildView: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var age = 10

    var body: some View {
        NavigationView {
            Form {
                Section("Profile") {
                    TextField("Name", text: $name)

                    Stepper("Age: \(age)", value: $age, in: 1...18)
                }
            }
            .navigationTitle("Add Child")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        // Add child
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

struct NotificationSettingsView: View {
    @State private var requestNotifications = true
    @State private var alertNotifications = true
    @State private var dailyReports = true
    @State private var weeklyReports = true

    var body: some View {
        Form {
            Section {
                Toggle("New Requests", isOn: $requestNotifications)
                Toggle("Alerts & Warnings", isOn: $alertNotifications)
            }

            Section("Reports") {
                Toggle("Daily Summary", isOn: $dailyReports)
                Toggle("Weekly Summary", isOn: $weeklyReports)
            }
        }
        .navigationTitle("Notifications")
    }
}

struct SubscriptionView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Current Plan
                VStack(spacing: 12) {
                    Text("Current Plan")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Premium")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text("Billed monthly")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Text("$9.99/mo")
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()

                // Features
                VStack(alignment: .leading, spacing: 12) {
                    Text("Included Features")
                        .font(.headline)

                    FeatureRow(icon: "checkmark.circle.fill", text: "Unlimited children")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Real-time monitoring")
                    FeatureRow(icon: "checkmark.circle.fill", text: "App & web filtering")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Location tracking")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Detailed reports")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Priority support")
                }
                .padding()

                // Manage Button
                Button {
                    // Manage subscription
                } label: {
                    Text("Manage Subscription")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding()
            }
        }
        .navigationTitle("Subscription")
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.green)
            Text(text)
        }
    }
}

@MainActor
class FamilyManagementViewModel: ObservableObject {
    @Published var children: [Child] = []

    private let apiClient = APIClient.shared

    func loadChildren() async {
        do {
            children = try await apiClient.getChildren()
        } catch {
            // Handle error
        }
    }

    func deleteChildren(at offsets: IndexSet) async {
        for index in offsets {
            let child = children[index]
            do {
                try await apiClient.deleteChild(id: child.id)
                children.remove(at: index)
            } catch {
                // Handle error
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthenticationManager.shared)
}
