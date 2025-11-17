//
//  ContentFilterView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct ContentFilterView: View {
    let child: Child
    @StateObject private var viewModel: ContentFilterViewModel

    init(child: Child) {
        self.child = child
        self._viewModel = StateObject(wrappedValue: ContentFilterViewModel(child: child))
    }

    var body: some View {
        List {
            Section {
                Toggle("Safe Browsing", isOn: $viewModel.safeBrowserEnabled)
                Toggle("Safe Search", isOn: $viewModel.safeSearchEnabled)
            }

            Section("Filter Level") {
                Picker("Level", selection: $viewModel.filterLevel) {
                    ForEach(FilterLevel.allCases, id: \.self) { level in
                        VStack(alignment: .leading) {
                            Text(level.displayName)
                            Text(level.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .tag(level)
                    }
                }
                .pickerStyle(.inline)
            }

            Section("Blocked Categories") {
                ForEach(ContentCategory.allCases, id: \.self) { category in
                    Toggle(isOn: Binding(
                        get: { viewModel.blockedCategories.contains(category) },
                        set: { isOn in
                            if isOn {
                                viewModel.blockedCategories.insert(category)
                            } else {
                                viewModel.blockedCategories.remove(category)
                            }
                        }
                    )) {
                        Label(category.displayName, systemImage: category.icon)
                    }
                }
            }

            Section("Recent Blocks") {
                ForEach(viewModel.recentBlocks) { block in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(block.url)
                            .font(.subheadline)
                            .lineLimit(1)

                        HStack {
                            Label(block.category.displayName, systemImage: block.category.icon)
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Spacer()

                            Text(block.timestamp.relativeTimeString)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Content Filter")
        .task {
            await viewModel.loadConfig()
        }
        .onChange(of: viewModel.filterLevel) { _ in
            Task { await viewModel.saveConfig() }
        }
        .onChange(of: viewModel.safeBrowserEnabled) { _ in
            Task { await viewModel.saveConfig() }
        }
        .onChange(of: viewModel.safeSearchEnabled) { _ in
            Task { await viewModel.saveConfig() }
        }
        .onChange(of: viewModel.blockedCategories) { _ in
            Task { await viewModel.saveConfig() }
        }
    }
}

@MainActor
class ContentFilterViewModel: ObservableObject {
    @Published var filterLevel: FilterLevel = .moderate
    @Published var safeBrowserEnabled = true
    @Published var safeSearchEnabled = true
    @Published var blockedCategories: Set<ContentCategory> = []
    @Published var recentBlocks: [BlockedAttempt] = []

    private let child: Child
    private let apiClient = APIClient.shared

    init(child: Child) {
        self.child = child
    }

    func loadConfig() async {
        do {
            let config = try await apiClient.getContentFilter(childId: child.id)
            self.filterLevel = config.filterLevel
            self.safeBrowserEnabled = config.safeBrowserEnabled
            self.safeSearchEnabled = config.safeSearchEnabled
            self.blockedCategories = config.blockedCategories

            // Load recent blocks
            self.recentBlocks = try await apiClient.getBlockedAttempts(childId: child.id)
        } catch {
            // Handle error
        }
    }

    func saveConfig() async {
        let config = ContentFilterConfig(
            childId: child.id,
            filterLevel: filterLevel,
            blockedCategories: blockedCategories,
            safeBrowserEnabled: safeBrowserEnabled,
            safeSearchEnabled: safeSearchEnabled
        )

        do {
            _ = try await apiClient.updateContentFilter(config)
        } catch {
            // Handle error
        }
    }
}

#Preview {
    NavigationView {
        ContentFilterView(child: Child(
            id: "1",
            userId: "1",
            familyId: "1",
            name: "Emma",
            age: 12
        ))
    }
}
