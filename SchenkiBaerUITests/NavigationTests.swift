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

    /// From a person's page, a gift opens as a step to the left, and back returns to the person; going back and
    /// forth never piles up pages.
    @MainActor
    func testGoingBackAndForthBetweenAPersonAndAGift() {
        let app = launch()
        app.tabBars.buttons["Personen"].tap()
        app.cells.containing(.staticText, identifier: "Anna Schmidt").firstMatch.tap()
        app.staticTexts["Wollschal"].tap()
        XCTAssertTrue(app.navigationBars["Wollschal"].waitForExistence(timeout: 2))

        app.buttons["Für, Anna Schmidt"].tap()
        XCTAssertTrue(app.staticTexts["Wollschal"].waitForExistence(timeout: 2))
        app.staticTexts["Wollschal"].tap()
        XCTAssertTrue(app.navigationBars["Wollschal"].waitForExistence(timeout: 2))

        // Back goes to the person's page, then to the people list.
        app.navigationBars.buttons["Zurück"].tap()
        XCTAssertTrue(app.buttons["Bestehendes Geschenk zuordnen"].waitForExistence(timeout: 2))
        XCTAssertFalse(app.navigationBars["Wollschal"].exists)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Personen"].waitForExistence(timeout: 2))
    }

    /// Each person giving a gift together with you links to their page, like its recipients do.
    @MainActor
    func testAGiftLinksToThePeopleGivingItTogether() {
        let app = launch()
        app.cells.containing(.staticText, identifier: "Konzertkarten").firstMatch.tap()
        app.buttons["Gemeinsam mit, Clara Becker"].tap()
        XCTAssertTrue(app.staticTexts["Clara Becker"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["Schenkt mit"].exists)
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

    /// The hint below the last card is a list row too, but swiping on it changes tabs like the background.
    @MainActor
    func testSwipingOnTheSwipeHintMovesBetweenTabs() {
        let app = launch()
        // The cookbook is the last card; the hint follows right below it.
        let lastCard = app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch
        XCTAssertTrue(lastCard.waitForExistence(timeout: 5))
        for _ in 0..<4 where !lastCard.isHittable {
            app.swipeUp()
        }
        let hint = lastCard.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 1))
            .withOffset(CGVector(dx: 0, dy: 30))
        let left = lastCard.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 1))
            .withOffset(CGVector(dx: 0, dy: 30))

        hint.press(forDuration: 0.05, thenDragTo: left, withVelocity: .fast, thenHoldForDuration: 0)
        XCTAssertTrue(app.navigationBars["Personen"].waitForExistence(timeout: 2))
    }
}
