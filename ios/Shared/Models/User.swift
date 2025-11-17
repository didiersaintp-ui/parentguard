//
//  User.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// User account model
public struct User: Codable, Identifiable, Equatable {
    public let id: String
    public let email: String
    public let name: String
    public let role: UserRole
    public let familyId: String?
    public let createdAt: Date
    public let updatedAt: Date
    public var avatarURL: URL?
    public var phoneNumber: String?
    public var isEmailVerified: Bool

    public init(
        id: String,
        email: String,
        name: String,
        role: UserRole,
        familyId: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        avatarURL: URL? = nil,
        phoneNumber: String? = nil,
        isEmailVerified: Bool = false
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.role = role
        self.familyId = familyId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.avatarURL = avatarURL
        self.phoneNumber = phoneNumber
        self.isEmailVerified = isEmailVerified
    }
}

/// User roles in the system
public enum UserRole: String, Codable, CaseIterable {
    case parent = "parent"
    case child = "child"
    case admin = "admin"

    public var displayName: String {
        switch self {
        case .parent: return "Parent"
        case .child: return "Child"
        case .admin: return "Administrator"
        }
    }
}
