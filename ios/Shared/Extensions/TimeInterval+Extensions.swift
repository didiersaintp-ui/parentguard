//
//  TimeInterval+Extensions.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

public extension TimeInterval {
    /// Format as hours and minutes (e.g., "2h 30m")
    var formattedDuration: String {
        let hours = Int(self) / 3600
        let minutes = Int(self) % 3600 / 60

        if hours > 0 && minutes > 0 {
            return "\(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "< 1m"
        }
    }

    /// Format as detailed duration (e.g., "2 hours 30 minutes")
    var detailedDuration: String {
        let hours = Int(self) / 3600
        let minutes = Int(self) % 3600 / 60

        var components: [String] = []

        if hours > 0 {
            components.append("\(hours) \(hours == 1 ? "hour" : "hours")")
        }

        if minutes > 0 {
            components.append("\(minutes) \(minutes == 1 ? "minute" : "minutes")")
        }

        if components.isEmpty {
            return "Less than 1 minute"
        }

        return components.joined(separator: " ")
    }

    /// Convert to hours
    var hours: Double {
        self / 3600
    }

    /// Convert to minutes
    var minutes: Double {
        self / 60
    }
}
