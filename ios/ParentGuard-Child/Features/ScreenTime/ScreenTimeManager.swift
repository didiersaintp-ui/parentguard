//
//  ScreenTimeManager.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings

@MainActor
class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published var isAuthorized = false
    @Published var currentUsage: [String: TimeInterval] = [:] // bundleId -> usage
    @Published var blockedApps: Set<String> = []

    private let center = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()

    private init() {
        checkAuthorization()
    }

    // MARK: - Authorization

    func checkAuthorization() {
        isAuthorized = center.authorizationStatus == .approved
    }

    func requestAuthorization() async throws {
        try await center.requestAuthorization(for: .individual)
        checkAuthorization()
    }

    // MARK: - Monitoring

    func startMonitoring() {
        guard isAuthorized else { return }

        // Set up DeviceActivity monitoring
        // This would use DeviceActivityMonitor extension to track usage
    }

    func stopMonitoring() {
        // Clean up monitoring
    }

    // MARK: - App Blocking

    func applyRestrictions(limits: [AppTimeLimit]) async {
        guard isAuthorized else { return }

        // Clear existing restrictions
        store.clearAllSettings()

        // Apply new restrictions
        for limit in limits {
            if let bundleId = limit.bundleId {
                // Block specific app if limit exceeded
                if shouldBlockApp(bundleId, limit: limit) {
                    blockApp(bundleId)
                }
            } else if let category = limit.category {
                // Block category if limit exceeded
                if shouldBlockCategory(category, limit: limit) {
                    blockCategory(category)
                }
            }
        }
    }

    private func shouldBlockApp(_ bundleId: String, limit: AppTimeLimit) -> Bool {
        guard let usage = currentUsage[bundleId] else { return false }
        return usage >= limit.duration && limit.isEnabled
    }

    private func shouldBlockCategory(_ category: AppCategory, limit: AppTimeLimit) -> Bool {
        // Calculate total usage for category
        let categoryUsage = currentUsage
            .filter { isInCategory($0.key, category: category) }
            .reduce(0) { $0 + $1.value }

        return categoryUsage >= limit.duration && limit.isEnabled
    }

    private func isInCategory(_ bundleId: String, category: AppCategory) -> Bool {
        // This would map bundle IDs to categories
        // For now, simplified
        return false
    }

    private func blockApp(_ bundleId: String) {
        // Use ManagedSettings to block the app
        blockedApps.insert(bundleId)

        // This would actually block the app using ShieldConfiguration
        // store.shield.applications = blockedApplications
    }

    private func blockCategory(_ category: AppCategory) {
        // Block all apps in category
    }

    func unblockApp(_ bundleId: String) {
        blockedApps.remove(bundleId)
        // Update store
    }

    // MARK: - Downtime

    func applyDowntime(_ schedule: DowntimeSchedule) {
        guard isAuthorized else { return }

        // Check if current time is in downtime
        if isInDowntime(schedule) {
            // Block all apps except allowed ones
            blockAllAppsExcept(schedule.allowedApps)
        }
    }

    private func isInDowntime(_ schedule: DowntimeSchedule) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        let currentDay = calendar.component(.weekday, from: now)

        guard let weekday = Weekday.from(calendarWeekday: currentDay),
              schedule.days.contains(weekday) else {
            return false
        }

        // Check time range
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"

        guard let startTime = formatter.date(from: schedule.startTime),
              let endTime = formatter.date(from: schedule.endTime) else {
            return false
        }

        let currentTime = formatter.date(from: formatter.string(from: now))!

        return currentTime >= startTime && currentTime <= endTime
    }

    private func blockAllAppsExcept(_ allowedBundleIds: [String]) {
        // Use ManagedSettings to block all apps except allowed ones
    }

    // MARK: - Usage Reporting

    func reportUsage() async {
        guard let childId = DeviceManager.shared.childId,
              let deviceId = DeviceManager.shared.deviceId else {
            return
        }

        // Collect usage data
        let appUsages = currentUsage.map { bundleId, duration in
            AppUsage(
                bundleId: bundleId,
                appName: getAppName(for: bundleId),
                duration: duration,
                category: .other
            )
        }

        let usage = ScreenTimeUsage(
            childId: childId,
            deviceId: deviceId,
            date: Date(),
            totalScreenTime: appUsages.reduce(0) { $0 + $1.duration },
            appUsages: appUsages
        )

        // Submit to backend
        do {
            try await APIClient.shared.submitScreenTimeUsage(usage)
        } catch {
            print("Failed to report usage: \(error)")
        }
    }

    private func getAppName(for bundleId: String) -> String {
        // This would look up the app name from bundle ID
        return bundleId.components(separatedBy: ".").last ?? bundleId
    }
}

// MARK: - Extensions

extension Weekday {
    static func from(calendarWeekday: Int) -> Weekday? {
        // Calendar weekday: 1 = Sunday, 2 = Monday, etc.
        switch calendarWeekday {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return nil
        }
    }
}
