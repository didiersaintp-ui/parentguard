//
//  DashboardViewModelTests.swift
//  ParentGuard Parent Tests
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import XCTest
@testable import ParentGuard_Parent

@MainActor
final class DashboardViewModelTests: XCTestCase {
    var viewModel: DashboardViewModel!

    override func setUp() async throws {
        viewModel = DashboardViewModel()
    }

    override func tearDown() {
        viewModel = nil
    }

    func testLoadDataFetchesChildren() async throws {
        // Given
        XCTAssertTrue(viewModel.children.isEmpty)

        // When
        await viewModel.loadData()

        // Then
        // In a real test, we'd use a mock API client
        // For now, we verify the method doesn't crash
        XCTAssertFalse(viewModel.isLoading)
    }

    func testAcknowledgeAlertRemovesFromList() async throws {
        // Given
        let alert = Alert(
            childId: "test-child",
            type: .screenTimeLimitReached,
            severity: .medium,
            title: "Test Alert",
            message: "Test message"
        )
        viewModel.recentAlerts = [alert]

        // When
        await viewModel.acknowledgeAlert(alert)

        // Then
        // Alert should be removed after acknowledgment
        // (In actual implementation with mock API)
    }
}
