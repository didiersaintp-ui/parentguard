//
//  DashboardViewModel.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import Combine

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var children: [Child] = []
    @Published var recentAlerts: [Alert] = []
    @Published var todayUsage: [String: ScreenTimeUsage] = [:] // childId -> usage
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        setupWebSocketListeners()
    }

    // MARK: - Data Loading

    func loadData() async {
        isLoading = true
        error = nil

        do {
            async let childrenTask = apiClient.getChildren()
            async let alertsTask = apiClient.getAlerts(isRead: false)

            children = try await childrenTask
            recentAlerts = try await alertsTask

            // Load today's usage for each child
            let today = Date()
            for child in children {
                if let usage = try? await apiClient.getScreenTimeUsage(
                    childId: child.id,
                    startDate: today.startOfDay,
                    endDate: today.endOfDay
                ).first {
                    todayUsage[child.id] = usage
                }
            }

            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    // MARK: - WebSocket Updates

    private func setupWebSocketListeners() {
        Task {
            for await message in await WebSocketClient.shared.messages.values {
                await handleWebSocketMessage(message)
            }
        }
    }

    private func handleWebSocketMessage(_ message: WebSocketMessage) async {
        switch message.type {
        case .deviceStatusUpdate:
            if case .deviceStatus(let payload) = message.payload {
                updateChildStatus(childId: payload.childId, isOnline: payload.isOnline)
            }

        case .newAlert:
            if case .alert(let alert) = message.payload {
                recentAlerts.insert(alert, at: 0)
            }

        case .screenTimeUpdate:
            if case .screenTime(let usage) = message.payload {
                todayUsage[usage.childId] = usage
            }

        default:
            break
        }
    }

    private func updateChildStatus(childId: String, isOnline: Bool) {
        if let index = children.firstIndex(where: { $0.id == childId }) {
            var updatedChild = children[index]
            updatedChild.isOnline = isOnline
            updatedChild.lastSeen = Date()
            children[index] = updatedChild
        }
    }

    // MARK: - Quick Actions

    func acknowledgeAlert(_ alert: Alert) async {
        do {
            try await apiClient.markAlertAsRead(id: alert.id)
            recentAlerts.removeAll { $0.id == alert.id }
        } catch {
            self.error = error.localizedDescription
        }
    }
}
