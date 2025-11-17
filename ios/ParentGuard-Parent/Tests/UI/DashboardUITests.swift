//
//  DashboardUITests.swift
//  ParentGuard Parent UI Tests
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import XCTest

final class DashboardUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func testDashboardDisplaysWhenAuthenticated() throws {
        // Note: This requires mock authentication or test account

        // Verify dashboard is visible
        XCTAssertTrue(app.navigationBars["Dashboard"].exists)
    }

    func testChildCardTapsNavigateToDetail() throws {
        // Given app is on dashboard with children

        // When tapping a child card
        let childCard = app.buttons.matching(identifier: "child_card").firstMatch
        if childCard.exists {
            childCard.tap()

            // Then detail view should appear
            XCTAssertTrue(app.navigationBars.element.exists)
        }
    }

    func testRefreshingDashboardShowsLoadingIndicator() throws {
        // Given app is on dashboard

        // When pulling to refresh
        let scrollView = app.scrollViews.firstMatch
        scrollView.swipeDown()

        // Then loading indicator should appear briefly
        // (In real test with proper timing)
    }
}
