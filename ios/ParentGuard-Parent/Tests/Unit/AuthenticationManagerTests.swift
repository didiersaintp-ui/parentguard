//
//  AuthenticationManagerTests.swift
//  ParentGuard Parent Tests
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import XCTest
@testable import ParentGuard_Parent

@MainActor
final class AuthenticationManagerTests: XCTestCase {
    var authManager: AuthenticationManager!

    override func setUp() {
        authManager = AuthenticationManager.shared
    }

    func testInitialStateIsNotAuthenticated() {
        XCTAssertFalse(authManager.isAuthenticated)
        XCTAssertNil(authManager.currentUser)
    }

    func testLoginWithValidCredentials() async {
        // This would use a mock API client in real tests
        // For now, we verify the structure

        let email = "test@example.com"
        let password = "password123"

        await authManager.login(email: email, password: password)

        // Verify loading states
        XCTAssertFalse(authManager.isLoading)
    }

    func testLogoutClearsUserData() async {
        // Given
        authManager.isAuthenticated = true

        // When
        await authManager.logout()

        // Then
        XCTAssertFalse(authManager.isAuthenticated)
        XCTAssertNil(authManager.currentUser)
    }
}
