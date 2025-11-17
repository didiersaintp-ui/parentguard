//
//  Request.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// Child request to parent
public struct ChildRequest: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let childName: String
    public let requestType: RequestType
    public let status: RequestStatus
    public let message: String?
    public let metadata: RequestMetadata
    public let createdAt: Date
    public let updatedAt: Date
    public var respondedAt: Date?
    public var parentResponse: ParentResponse?

    public init(
        id: String = UUID().uuidString,
        childId: String,
        childName: String,
        requestType: RequestType,
        status: RequestStatus = .pending,
        message: String? = nil,
        metadata: RequestMetadata,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        respondedAt: Date? = nil,
        parentResponse: ParentResponse? = nil
    ) {
        self.id = id
        self.childId = childId
        self.childName = childName
        self.requestType = requestType
        self.status = status
        self.message = message
        self.metadata = metadata
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.respondedAt = respondedAt
        self.parentResponse = parentResponse
    }
}

public enum RequestType: String, Codable {
    case moreTime = "more_time"
    case appUnlock = "app_unlock"
    case urlAccess = "url_access"
    case locationPermission = "location_permission"
    case general = "general"

    public var displayName: String {
        switch self {
        case .moreTime: return "More Time"
        case .appUnlock: return "App Unlock"
        case .urlAccess: return "Website Access"
        case .locationPermission: return "Location Permission"
        case .general: return "General Request"
        }
    }

    public var icon: String {
        switch self {
        case .moreTime: return "clock.badge.plus"
        case .appUnlock: return "lock.open.fill"
        case .urlAccess: return "safari.fill"
        case .locationPermission: return "location.fill"
        case .general: return "questionmark.circle.fill"
        }
    }
}

public enum RequestStatus: String, Codable {
    case pending = "pending"
    case approved = "approved"
    case rejected = "rejected"
    case expired = "expired"

    public var displayName: String {
        rawValue.capitalized
    }

    public var color: String {
        switch self {
        case .pending: return "orange"
        case .approved: return "green"
        case .rejected: return "red"
        case .expired: return "gray"
        }
    }
}

public struct RequestMetadata: Codable, Equatable {
    public let appBundleId: String?
    public let appName: String?
    public let url: String?
    public let requestedDuration: TimeInterval?
    public let currentUsage: TimeInterval?
    public let limitAmount: TimeInterval?

    public init(
        appBundleId: String? = nil,
        appName: String? = nil,
        url: String? = nil,
        requestedDuration: TimeInterval? = nil,
        currentUsage: TimeInterval? = nil,
        limitAmount: TimeInterval? = nil
    ) {
        self.appBundleId = appBundleId
        self.appName = appName
        self.url = url
        self.requestedDuration = requestedDuration
        self.currentUsage = currentUsage
        self.limitAmount = limitAmount
    }
}

public struct ParentResponse: Codable, Equatable {
    public let approved: Bool
    public let message: String?
    public let grantedDuration: TimeInterval?
    public let expiresAt: Date?

    public init(
        approved: Bool,
        message: String? = nil,
        grantedDuration: TimeInterval? = nil,
        expiresAt: Date? = nil
    ) {
        self.approved = approved
        self.message = message
        self.grantedDuration = grantedDuration
        self.expiresAt = expiresAt
    }
}
