//
//  Alert.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// System alert/notification
public struct Alert: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let type: AlertType
    public let severity: AlertSeverity
    public let title: String
    public let message: String
    public let metadata: [String: String]
    public let timestamp: Date
    public var isRead: Bool
    public var isAcknowledged: Bool

    public init(
        id: String = UUID().uuidString,
        childId: String,
        type: AlertType,
        severity: AlertSeverity,
        title: String,
        message: String,
        metadata: [String: String] = [:],
        timestamp: Date = Date(),
        isRead: Bool = false,
        isAcknowledged: Bool = false
    ) {
        self.id = id
        self.childId = childId
        self.type = type
        self.severity = severity
        self.title = title
        self.message = message
        self.metadata = metadata
        self.timestamp = timestamp
        self.isRead = isRead
        self.isAcknowledged = isAcknowledged
    }
}

public enum AlertType: String, Codable {
    case screenTimeLimitReached = "screen_time_limit_reached"
    case appBlocked = "app_blocked"
    case urlBlocked = "url_blocked"
    case geofenceEntered = "geofence_entered"
    case geofenceExited = "geofence_exited"
    case sosActivated = "sos_activated"
    case deviceOffline = "device_offline"
    case tamperDetected = "tamper_detected"
    case unusualActivity = "unusual_activity"
    case lowBattery = "low_battery"

    public var displayName: String {
        switch self {
        case .screenTimeLimitReached: return "Screen Time Limit Reached"
        case .appBlocked: return "App Blocked"
        case .urlBlocked: return "Website Blocked"
        case .geofenceEntered: return "Location Alert"
        case .geofenceExited: return "Location Alert"
        case .sosActivated: return "SOS Alert"
        case .deviceOffline: return "Device Offline"
        case .tamperDetected: return "Tamper Detected"
        case .unusualActivity: return "Unusual Activity"
        case .lowBattery: return "Low Battery"
        }
    }

    public var icon: String {
        switch self {
        case .screenTimeLimitReached: return "clock.badge.exclamationmark"
        case .appBlocked: return "app.badge.fill"
        case .urlBlocked: return "safari.fill"
        case .geofenceEntered, .geofenceExited: return "location.fill"
        case .sosActivated: return "exclamationmark.triangle.fill"
        case .deviceOffline: return "wifi.slash"
        case .tamperDetected: return "shield.slash.fill"
        case .unusualActivity: return "exclamationmark.circle.fill"
        case .lowBattery: return "battery.25"
        }
    }
}

public enum AlertSeverity: String, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"

    public var color: String {
        switch self {
        case .low: return "blue"
        case .medium: return "yellow"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
}
