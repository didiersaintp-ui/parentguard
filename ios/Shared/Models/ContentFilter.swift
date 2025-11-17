// //  ContentFilter.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// Content filtering configuration
public struct ContentFilterConfig: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let isEnabled: Bool
    public let filterLevel: FilterLevel
    public let blockedCategories: Set<ContentCategory>
    public let whitelist: [String] // URLs
    public let blacklist: [String] // URLs
    public let safeBrowserEnabled: Bool
    public let safeSearchEnabled: Bool
    public let updatedAt: Date

    public init(
        id: String = UUID().uuidString,
        childId: String,
        isEnabled: Bool = true,
        filterLevel: FilterLevel = .moderate,
        blockedCategories: Set<ContentCategory> = [],
        whitelist: [String] = [],
        blacklist: [String] = [],
        safeBrowserEnabled: Bool = true,
        safeSearchEnabled: Bool = true,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.childId = childId
        self.isEnabled = isEnabled
        self.filterLevel = filterLevel
        self.blockedCategories = blockedCategories
        self.whitelist = whitelist
        self.blacklist = blacklist
        self.safeBrowserEnabled = safeBrowserEnabled
        self.safeSearchEnabled = safeSearchEnabled
        self.updatedAt = updatedAt
    }
}

public enum FilterLevel: String, Codable, CaseIterable {
    case strict = "strict"
    case moderate = "moderate"
    case light = "light"
    case custom = "custom"

    public var displayName: String {
        rawValue.capitalized
    }

    public var description: String {
        switch self {
        case .strict:
            return "Block all potentially inappropriate content"
        case .moderate:
            return "Block explicit content and most mature content"
        case .light:
            return "Block only explicit content"
        case .custom:
            return "Custom filtering rules"
        }
    }
}

public enum ContentCategory: String, Codable, CaseIterable, Hashable {
    case adult = "adult"
    case violence = "violence"
    case gambling = "gambling"
    case drugs = "drugs"
    case weapons = "weapons"
    case hate = "hate"
    case socialMedia = "social_media"
    case streaming = "streaming"
    case gaming = "gaming"
    case shopping = "shopping"
    case dating = "dating"

    public var displayName: String {
        switch self {
        case .adult: return "Adult Content"
        case .violence: return "Violence"
        case .gambling: return "Gambling"
        case .drugs: return "Drugs & Alcohol"
        case .weapons: return "Weapons"
        case .hate: return "Hate & Harassment"
        case .socialMedia: return "Social Media"
        case .streaming: return "Streaming Sites"
        case .gaming: return "Online Gaming"
        case .shopping: return "Shopping Sites"
        case .dating: return "Dating Sites"
        }
    }

    public var icon: String {
        switch self {
        case .adult: return "eye.slash.fill"
        case .violence: return "exclamationmark.triangle.fill"
        case .gambling: return "dice.fill"
        case .drugs: return "pills.fill"
        case .weapons: return "shield.slash.fill"
        case .hate: return "hand.raised.slash.fill"
        case .socialMedia: return "person.2.fill"
        case .streaming: return "play.tv.fill"
        case .gaming: return "gamecontroller.fill"
        case .shopping: return "cart.fill"
        case .dating: return "heart.fill"
        }
    }
}

/// Blocked attempt log
public struct BlockedAttempt: Codable, Identifiable, Equatable {
    public let id: String
    public let childId: String
    public let deviceId: String
    public let url: String
    public let category: ContentCategory
    public let timestamp: Date
    public var isReviewed: Bool

    public init(
        id: String = UUID().uuidString,
        childId: String,
        deviceId: String,
        url: String,
        category: ContentCategory,
        timestamp: Date = Date(),
        isReviewed: Bool = false
    ) {
        self.id = id
        self.childId = childId
        self.deviceId = deviceId
        self.url = url
        self.category = category
        self.timestamp = timestamp
        self.isReviewed = isReviewed
    }
}
