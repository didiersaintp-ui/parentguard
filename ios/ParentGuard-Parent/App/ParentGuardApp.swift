//
//  ParentGuardApp.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

@main
struct ParentGuardApp: App {
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var appState = AppState.shared

    init() {
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    MainTabView()
                        .environmentObject(authManager)
                        .environmentObject(appState)
                } else {
                    AuthenticationView()
                        .environmentObject(authManager)
                }
            }
            .onAppear {
                Task {
                    await authManager.checkAuthentication()
                }
            }
        }
    }

    private func configureAppearance() {
        // Configure global appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
}

/// Global app state management
@MainActor
class AppState: ObservableObject {
    static let shared = AppState()

    @Published var selectedChild: Child?
    @Published var unreadRequestCount: Int = 0
    @Published var unreadAlertCount: Int = 0

    private init() {}

    func reset() {
        selectedChild = nil
        unreadRequestCount = 0
        unreadAlertCount = 0
    }
}
