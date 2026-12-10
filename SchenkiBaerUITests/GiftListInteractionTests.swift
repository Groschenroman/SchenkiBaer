import XCTest

/// Checks the swipe gestures in the gift list on the real app with sample data.
final class GiftListInteractionTests: XCTestCase {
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

    /// The sample gift "Kochbuch „Levante“" starts as "Idee".
    @MainActor
    private func cookbook(in app: XCUIApplication) -> XCUIElement {
        app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch
    }

    /// The cookbook is the last card, below the visible part of the list at first.
    @MainActor
    private func scrollToCookbook(in app: XCUIApplication) -> XCUIElement {
        let cell = cookbook(in: app)
        _ = cell.waitForExistence(timeout: 2)
        for _ in 0..<4 where !(cell.exists && cell.isHittable) {
            app.swipeUp()
        }
        return cell
    }

    /// The card's status line, e.g. "Idee · 14. März 2027": the status comes first, the date after it.
    @MainActor
    private func statusLine(_ status: String, in cell: XCUIElement) -> XCUIElement {
        cell.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", status)).firstMatch
    }

    @MainActor
    func testSwipingRightShowsTheOtherStatusesAndAppliesOne() throws {
        let app = launch()
        let cell = scrollToCookbook(in: app)
        XCTAssertTrue(cell.waitForExistence(timeout: 5))

        cell.swipeRight()
        let ordered = app.buttons["Bestellt"]
        XCTAssertTrue(ordered.waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["In Arbeit"].exists)
        XCTAssertTrue(app.buttons["Bereit"].exists)
        XCTAssertTrue(app.buttons["Verschenkt"].exists)
        XCTAssertFalse(app.buttons["Idee"].exists, "The current status has no button")
        // The squeezed gift title is shortened on purpose; VoiceOver reads it in full.
        try AccessibilityAuditTests.audit(app)

        ordered.tap()
        XCTAssertTrue(statusLine("Bestellt", in: cookbook(in: app)).waitForExistence(timeout: 2))
        XCTAssertFalse(app.buttons["In Arbeit"].exists, "The buttons go away after choosing")
    }

    @MainActor
    func testTappingElsewhereHidesTheStatusButtons() {
        let app = launch()
        let cell = scrollToCookbook(in: app)
        XCTAssertTrue(cell.waitForExistence(timeout: 5))

        cell.swipeRight()
        XCTAssertTrue(app.buttons["Bestellt"].waitForExistence(timeout: 2))

        // Tap the squeezed gift itself: the row goes back without opening the gift.
        statusLine("Idee", in: cell).tap()
        XCTAssertFalse(app.buttons["Bestellt"].waitForExistence(timeout: 1))
        XCTAssertFalse(app.buttons["Bearbeiten"].exists)
    }

    @MainActor
    func testSwipingLeftAsksBeforeDeleting() {
        let app = launch()
        let cell = scrollToCookbook(in: app)
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        let count = app.cells.count

        cell.swipeLeft()
        app.buttons["Löschen"].firstMatch.tap()
        let confirm = app.buttons.matching(identifier: "Löschen").element(boundBy: 0)
        XCTAssertTrue(app.staticTexts["„Kochbuch „Levante““ löschen?"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.cells.count, count, "Nothing is deleted before confirming")

        confirm.tap()
        XCTAssertFalse(cookbook(in: app).waitForExistence(timeout: 1))
    }
}
