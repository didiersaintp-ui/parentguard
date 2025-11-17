//
//  ScreenTime.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// Screen time usage data
public struct ScreenTimeUsage: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let deviceId: String
    public let date: Date
    public let totalScreenTime: TimeInterval
    public let appUsages: [AppUsage]
    public let categoryUsages: [CategoryUsage]
    public let pickupCount: Int
    public let notificationCount: Int

    public init(
        id: String = UUID().uuidString,
        childId: String,
        deviceId: String,
        date: Date,
        totalScreenTime: TimeInterval,
        appUsages: [AppUsage] = [],
        categoryUsages: [CategoryUsage] = [],
        pickupCount: Int = 0,
        notificationCount: Int = 0
    ) {
        self.id = id
        self.childId = childId
        self.deviceId = deviceId
        self.date = date
        self.totalScreenTime = totalScreenTime
        self.appUsages = appUsages
        self.categoryUsages = categoryUsages
        self.pickupCount = pickupCount
        self.notificationCount = notificationCount
    }
}

/// Individual app usage
public struct AppUsage: Codable, Identifiable, Equatable {
    public let id: String
    public let bundleId: String
    public let appName: String
    public let duration: TimeInterval
    public let openCount: Int
    public let category: AppCategory
    public let iconURL: URL?

    public init(
        id: String = UUID().uuidString,
        bundleId: String,
        appName: String,
        duration: TimeInterval,
        openCount: Int = 1,
        category: AppCategory,
        iconURL: URL? = nil
    ) {
        self.id = id
        self.bundleId = bundleId
        self.appName = appName
        self.duration = duration
        self.openCount = openCount
        self.category = category
        self.iconURL = iconURL
    }
}

/// Category-based usage
public struct CategoryUsage: Codable, Identifiable, Equatable {
    public let id: String
    public let category: AppCategory
    public let duration: TimeInterval
    public let appCount: Int

    public init(
        id: String = UUID().uuidString,
        category: AppCategory,
        duration: TimeInterval,
        appCount: Int
    ) {
        self.id = id
        self.category = category
        self.duration = duration
        self.appCount = appCount
    }
}

/// App categories
public enum AppCategory: String, Codable, CaseIterable {
    case social = "social"
    case games = "games"
    case entertainment = "entertainment"
    case productivity = "productivity"
    case education = "education"
    case reading = "reading"
    case creativity = "creativity"
    case other = "other"

    public var displayName: String {
        switch self {
        case .social: return "Social"
        case .games: return "Games"
        case .entertainment: return "Entertainment"
        case .productivity: return "Productivity"
        case .education: return "Education"
        case .reading: return "Reading & Reference"
        case .creativity: return "Creativity"
        case .other: return "Other"
        }
    }

    public var color: String {
        switch self {
        case .social: return "blue"
        case .games: return "purple"
        case .entertainment: return "pink"
        case .productivity: return "green"
        case .education: return "orange"
        case .reading: return "indigo"
        case .creativity: return "yellow"
        case .other: return "gray"
        }
    }

    public var icon: String {
        switch self {
        case .social: return "person.2.fill"
        case .games: return "gamecontroller.fill"
        case .entertainment: return "play.rectangle.fill"
        case .productivity: return "doc.text.fill"
        case .education: return "book.fill"
        case .reading: return "text.book.closed.fill"
        case .creativity: return "paintbrush.fill"
        case .other: return "app.fill"
        }
    }
}

/// App time limit configuration
public struct AppTimeLimit: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let bundleId: String?
    public let category: AppCategory?
    public let limitType: LimitType
    public let duration: TimeInterval
    public let schedule: LimitSchedule
    public let isEnabled: Bool
    public let createdAt: Date
    public let updatedAt: Date

    public init(
        id: String = UUID().uuidString,
        childId: String,
        bundleId: String? = nil,
        category: AppCategory? = nil,
        limitType: LimitType,
        duration: TimeInterval,
        schedule: LimitSchedule,
        isEnabled: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.childId = childId
        self.bundleId = bundleId
        self.category = category
        self.limitType = limitType
        self.duration = duration
        self.schedule = schedule
        self.isEnabled = isEnabled
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public enum LimitType: String, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case custom = "custom"
}

public struct LimitSchedule: Codable, Equatable {
    public let days: Set<Weekday>
    public let startTime: String? // HH:mm format
    public let endTime: String?   // HH:mm format

    public init(
        days: Set<Weekday> = Set(Weekday.allCases),
        startTime: String? = nil,
        endTime: String? = nil
    ) {
        self.days = days
        self.startTime = startTime
        self.endTime = endTime
    }
}

public enum Weekday: String, Codable, CaseIterable, Hashable {
    case monday, tuesday, wednesday, thursday, friday, saturday, sunday

    public var displayName: String {
        rawValue.capitalized
    }

    public var shortName: String {
        String(rawValue.prefix(3)).capitalized
    }
}

/// Downtime schedule
public struct DowntimeSchedule: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let name: String
    public let startTime: String // HH:mm
    public let endTime: String   // HH:mm
    public let days: Set<Weekday>
    public let allowedApps: [String] // Bundle IDs
    public let isEnabled: Bool

    public init(
        id: String = UUID().uuidString,
        childId: String,
        name: String,
        startTime: String,
        endTime: String,
        days: Set<Weekday>,
        allowedApps: [String] = [],
        isEnabled: Bool = true
    ) {
        self.id = id
        self.childId = childId
        self.name = name
        self.startTime = startTime
        self.endTime = endTime
        self.days = days
        self.allowedApps = allowedApps
        self.isEnabled = isEnabled
    }
}
