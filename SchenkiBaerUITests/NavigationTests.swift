import XCTest

/// Checks moving around the app with sample data: links between a gift and its people don't pile up pages,
/// and swiping on a tab's background moves between the tabs.
final class NavigationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]
        app.launch()
        return app
    }

    /// Gift → its recipient → the same gift again goes back to the gift's page, one step from the list.
    @MainActor
    func testFollowingLinksBackToAGiftDoesNotPileUpPages() {
        let app = launch()
        app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch.tap()
        app.buttons["Für, Anna Schmidt"].tap()
        let book = app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch
        XCTAssertTrue(book.waitForExistence(timeout: 2))
        book.tap()

        XCTAssertTrue(app.navigationBars["Kochbuch „Levante“"].waitForExistence(timeout: 2))
        // Back goes straight to the list, not to Anna's page.
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 2))
    }

    /// Swipes on the background, below the cards, move through the tabs and back.
    @MainActor
    func testSwipingOnTheBackgroundMovesBetweenTabs() {
        let app = launch()
        let background = app.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.82))
        let left = app.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.82))
        func swipe(from start: XCUICoordinate, to end: XCUICoordinate) {
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0)
        }

        XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 5))
        swipe(from: background, to: left)
        XCTAssertTrue(app.navigationBars["Personen"].waitForExistence(timeout: 2))
        swipe(from: background, to: left)
        XCTAssertTrue(app.navigationBars["Einstellungen"].waitForExistence(timeout: 2))
        swipe(from: left, to: background)
        XCTAssertTrue(app.navigationBars["Personen"].waitForExistence(timeout: 2))
        swipe(from: left, to: background)
        XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 2))
    }
}
