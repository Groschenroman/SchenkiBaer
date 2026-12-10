import XCTest

/// Checks assigning gifts to people on the real app with sample data: several recipients for one gift, and
/// taking a gift off a person's page.
final class AssignmentTests: XCTestCase {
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

    /// The sample "Kochbuch „Levante“" is for Anna Schmidt; this adds Ben Wagner as a second recipient.
    @MainActor
    func testAGiftCanBeForSeveralPeople() {
        let app = launch()
        app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch.tap()
        app.buttons["Bearbeiten"].tap()
        // Labeled with its value, e.g. "Für, Anna Schmidt"; further down the form.
        let recipients = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Für'")).firstMatch
        for _ in 0..<3 where !recipients.isHittable {
            app.swipeUp()
        }
        recipients.tap()
        app.buttons["Ben Wagner"].tap()
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Sichern"].tap()

        // One "Für" row per recipient on the gift's page.
        XCTAssertTrue(app.buttons["Für, Anna Schmidt"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["Für, Ben Wagner"].exists)

        // And the gift shows on both people's pages.
        app.navigationBars.buttons.firstMatch.tap()
        app.tabBars.buttons["Personen"].tap()
        app.cells.containing(.staticText, identifier: "Ben Wagner").firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Kochbuch „Levante“"].waitForExistence(timeout: 2))
    }

    /// Swiping a gift on a person's page offers to unassign it; the gift itself stays.
    @MainActor
    func testUnassigningAGiftKeepsTheGift() {
        let app = launch()
        app.tabBars.buttons["Personen"].tap()
        app.cells.containing(.staticText, identifier: "Anna Schmidt").firstMatch.tap()
        let book = app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch
        XCTAssertTrue(book.waitForExistence(timeout: 2))

        book.swipeLeft()
        app.buttons["Zuordnung entfernen"].tap()
        XCTAssertFalse(book.waitForExistence(timeout: 1), "Gone from Anna's page")

        app.tabBars.buttons["Geschenke"].tap()
        XCTAssertTrue(app.staticTexts["Kochbuch „Levante“"].waitForExistence(timeout: 2), "Still in the gift list")
    }

    /// The form's status menu sets the new gift's status.
    @MainActor
    func testANewGiftGetsTheStatusChosenInTheForm() {
        let app = launch()
        app.buttons["Neues Geschenk"].tap()
        app.textFields["Titel"].typeText("Teekanne")
        app.buttons["Status"].tap()
        app.buttons["Bestellt"].tap()
        XCTAssertEqual(app.buttons["Status"].value as? String, "Bestellt")
        app.buttons["Sichern"].tap()
        // The status line reads "Bestellt", followed by the date if the gift has one.
        let status = app.cells.containing(.staticText, identifier: "Teekanne").staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Bestellt")).firstMatch
        XCTAssertTrue(status.waitForExistence(timeout: 2))
    }
}
