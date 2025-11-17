//
//  ChildAgentApp.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI
import FamilyControls

@main
struct ChildAgentApp: App {
    @StateObject private var deviceManager = DeviceManager.shared
    @StateObject private var screenTimeManager = ScreenTimeManager.shared

    init() {
        // Request Family Controls authorization on launch
        Task {
            await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if deviceManager.isPaired {
                    MainView()
                        .environmentObject(deviceManager)
                        .environmentObject(screenTimeManager)
                } else {
                    PairingView()
                        .environmentObject(deviceManager)
                }
            }
            .onAppear {
                Task {
                    await deviceManager.checkPairingStatus()
                }
            }
        }
    }
}
