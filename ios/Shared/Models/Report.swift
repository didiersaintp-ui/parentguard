//
//  Report.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// Activity report
public struct ActivityReport: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let reportType: ReportType
    public let startDate: Date
    public let endDate: Date
    public let summary: ReportSummary
    public let details: ReportDetails
    public let generatedAt: Date

    public init(
        id: String = UUID().uuidString,
        childId: String,
        reportType: ReportType,
        startDate: Date,
        endDate: Date,
        summary: ReportSummary,
        details: ReportDetails,
        generatedAt: Date = Date()
    ) {
        self.id = id
        self.childId = childId
        self.reportType = reportType
        self.startDate = startDate
        self.endDate = endDate
        self.summary = summary
        self.details = details
        self.generatedAt = generatedAt
    }
}

public enum ReportType: String, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case custom = "custom"

    public var displayName: String {
        switch self {
        case .daily: return "Daily Report"
        case .weekly: return "Weekly Report"
        case .monthly: return "Monthly Report"
        case .custom: return "Custom Report"
        }
    }
}

public struct ReportSummary: Codable, Equatable {
    public let totalScreenTime: TimeInterval
    public let averageDailyScreenTime: TimeInterval
    public let totalPickups: Int
    public let mostUsedApp: String?
    public let mostUsedCategory: AppCategory?
    public let comparisonPercentage: Double? // vs previous period

    public init(
        totalScreenTime: TimeInterval,
        averageDailyScreenTime: TimeInterval,
        totalPickups: Int,
        mostUsedApp: String? = nil,
        mostUsedCategory: AppCategory? = nil,
        comparisonPercentage: Double? = nil
    ) {
        self.totalScreenTime = totalScreenTime
        self.averageDailyScreenTime = averageDailyScreenTime
        self.totalPickups = totalPickups
        self.mostUsedApp = mostUsedApp
        self.mostUsedCategory = mostUsedCategory
        self.comparisonPercentage = comparisonPercentage
    }
}

public struct ReportDetails: Codable, Equatable {
    public let dailyBreakdown: [DailyUsage]
    public let appBreakdown: [AppUsage]
    public let categoryBreakdown: [CategoryUsage]
    public let hourlyHeatmap: [Int: TimeInterval] // hour -> duration

    public init(
        dailyBreakdown: [DailyUsage] = [],
        appBreakdown: [AppUsage] = [],
        categoryBreakdown: [CategoryUsage] = [],
        hourlyHeatmap: [Int: TimeInterval] = [:]
    ) {
        self.dailyBreakdown = dailyBreakdown
        self.appBreakdown = appBreakdown
        self.categoryBreakdown = categoryBreakdown
        self.hourlyHeatmap = hourlyHeatmap
    }
}

public struct DailyUsage: Codable, Identifiable, Equatable {
    public let id: String
    public let date: Date
    public let screenTime: TimeInterval
    public let pickups: Int

    public init(
        id: String = UUID().uuidString,
        date: Date,
        screenTime: TimeInterval,
        pickups: Int
    ) {
        self.id = id
        self.date = date
        self.screenTime = screenTime
        self.pickups = pickups
    }
}
