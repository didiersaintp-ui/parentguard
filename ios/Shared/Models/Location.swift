//
//  Location.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import CoreLocation

/// Location data point
public struct LocationData: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let deviceId: String
    public let latitude: Double
    public let longitude: Double
    public let accuracy: Double
    public let altitude: Double?
    public let speed: Double?
    public let timestamp: Date
    public let batteryLevel: Double?

    public init(
        id: String = UUID().uuidString,
        childId: String,
        deviceId: String,
        latitude: Double,
        longitude: Double,
        accuracy: Double,
        altitude: Double? = nil,
        speed: Double? = nil,
        timestamp: Date = Date(),
        batteryLevel: Double? = nil
    ) {
        self.id = id
        self.childId = childId
        self.deviceId = deviceId
        self.latitude = latitude
        self.longitude = longitude
        self.accuracy = accuracy
        self.altitude = altitude
        self.speed = speed
        self.timestamp = timestamp
        self.batteryLevel = batteryLevel
    }

    public var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/// Geofence configuration
public struct Geofence: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let name: String
    public let latitude: Double
    public let longitude: Double
    public let radius: Double // meters
    public let notifyOnEntry: Bool
    public let notifyOnExit: Bool
    public let isActive: Bool
    public let schedule: GeofenceSchedule?
    public let createdAt: Date
    public let updatedAt: Date

    public init(
        id: String = UUID().uuidString,
        childId: String,
        name: String,
        latitude: Double,
        longitude: Double,
        radius: Double,
        notifyOnEntry: Bool = true,
        notifyOnExit: Bool = true,
        isActive: Bool = true,
        schedule: GeofenceSchedule? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.childId = childId
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.notifyOnEntry = notifyOnEntry
        self.notifyOnExit = notifyOnExit
        self.isActive = isActive
        self.schedule = schedule
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

public struct GeofenceSchedule: Codable, Equatable {
    public let days: Set<Weekday>
    public let startTime: String?
    public let endTime: String?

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

/// Geofence event
public struct GeofenceEvent: Codable, Identifiable, Equatable {
    public let id: String
    public let geofenceId: String
    public let geofenceName: String
    public let childId: String
    public let eventType: GeofenceEventType
    public let location: LocationData
    public let timestamp: Date

    public init(
        id: String = UUID().uuidString,
        geofenceId: String,
        geofenceName: String,
        childId: String,
        eventType: GeofenceEventType,
        location: LocationData,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.geofenceId = geofenceId
        self.geofenceName = geofenceName
        self.childId = childId
        self.eventType = eventType
        self.location = location
        self.timestamp = timestamp
    }
}

public enum GeofenceEventType: String, Codable {
    case entry = "entry"
    case exit = "exit"

    public var displayName: String {
        switch self {
        case .entry: return "Entered"
        case .exit: return "Exited"
        }
    }
}

/// SOS alert
public struct SOSAlert: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let childName: String
    public let location: LocationData
    public let message: String?
    public let timestamp: Date
    public var isAcknowledged: Bool

    public init(
        id: String = UUID().uuidString,
        childId: String,
        childName: String,
        location: LocationData,
        message: String? = nil,
        timestamp: Date = Date(),
        isAcknowledged: Bool = false
    ) {
        self.id = id
        self.childId = childId
        self.childName = childName
        self.location = location
        self.message = message
        self.timestamp = timestamp
        self.isAcknowledged = isAcknowledged
    }
}
