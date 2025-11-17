//
//  Child.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// Child profile model
public struct Child: Codable, Identifiable, Equatable {
    public let id: String
    public let userId: String
    public let familyId: String
    public let name: String
    public let age: Int
    public let avatarURL: URL?
    public let devices: [Device]
    public let createdAt: Date
    public let updatedAt: Date

    // Current status
    public var currentDevice: Device?
    public var isOnline: Bool
    public var lastSeen: Date?

    public init(
        id: String,
        userId: String,
        familyId: String,
        name: String,
        age: Int,
        avatarURL: URL? = nil,
        devices: [Device] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        currentDevice: Device? = nil,
        isOnline: Bool = false,
        lastSeen: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.familyId = familyId
        self.name = name
        self.age = age
        self.avatarURL = avatarURL
        self.devices = devices
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.currentDevice = currentDevice
        self.isOnline = isOnline
        self.lastSeen = lastSeen
    }
}

/// Device information
public struct Device: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let name: String
    public let model: String
    public let osVersion: String
    public let platform: DevicePlatform
    public let isActive: Bool
    public let lastSyncedAt: Date?
    public var batteryLevel: Double?
    public var isCharging: Bool?

    public init(
        id: String,
        childId: String,
        name: String,
        model: String,
        osVersion: String,
        platform: DevicePlatform,
        isActive: Bool = true,
        lastSyncedAt: Date? = nil,
        batteryLevel: Double? = nil,
        isCharging: Bool? = nil
    ) {
        self.id = id
        self.childId = childId
        self.name = name
        self.model = model
        self.osVersion = osVersion
        self.platform = platform
        self.isActive = isActive
        self.lastSyncedAt = lastSyncedAt
        self.batteryLevel = batteryLevel
        self.isCharging = isCharging
    }
}

public enum DevicePlatform: String, Codable, CaseIterable {
    case ios = "ios"
    case android = "android"
    case windows = "windows"
    case macos = "macos"

    public var displayName: String {
        switch self {
        case .ios: return "iOS"
        case .android: return "Android"
        case .windows: return "Windows"
        case .macos: return "macOS"
        }
    }

    public var icon: String {
        switch self {
        case .ios: return "iphone"
        case .android: return "smartphone"
        case .windows: return "desktopcomputer"
        case .macos: return "laptopcomputer"
        }
    }
}
