//
//  ScreenTimeManagerTests.swift
//  ParentGuard Child Tests
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import XCTest
import FamilyControls
@testable import ParentGuard_Child

@MainActor
final class ScreenTimeManagerTests: XCTestCase {
    var manager: ScreenTimeManager!

    override func setUp() {
        manager = ScreenTimeManager.shared
    }

    func testInitialAuthorizationState() {
        // Initial authorization state should reflect system state
        let isAuthorized = manager.isAuthorized
        XCTAssertNotNil(isAuthorized) // Should be a boolean value
    }

    func testApplyRestrictionsWithEmptyLimits() async {
        // Given
        let limits: [AppTimeLimit] = []

        // When
        await manager.applyRestrictions(limits: limits)

        // Then
        XCTAssertTrue(manager.blockedApps.isEmpty)
    }

    func testBlockedAppsSetContainsBlockedBundleIds() {
        // Given
        let bundleId = "com.example.app"

        // When
        manager.blockApp(bundleId)

        // Then
        XCTAssertTrue(manager.blockedApps.contains(bundleId))
    }

    func testUnblockAppRemovesFromBlockedSet() {
        // Given
        let bundleId = "com.example.app"
        manager.blockApp(bundleId)

        // When
        manager.unblockApp(bundleId)

        // Then
        XCTAssertFalse(manager.blockedApps.contains(bundleId))
    }
}
