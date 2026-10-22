import XCTest

/// Takes a screenshot of every main screen in dark and light mode, for checking the design.
/// Skipped unless an output folder is given:
/// `TEST_RUNNER_SCREENSHOT_DIR=/some/folder xcodebuild test … -only-testing:SchenkiBaerUITests/ScreenshotTour`
final class ScreenshotTour: XCTestCase {
    @MainActor
    func testTour() throws {
        guard let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOT_DIR to take screenshots.")
        }
        for appearance in ["dark", "light"] {
            let app = XCUIApplication()
            app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-appearance", appearance]
            app.launch()

            func shoot(_ name: String) throws {
                Thread.sleep(forTimeInterval: 1)
                let url = URL(filePath: folder).appending(path: "\(appearance)-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }

            try shoot("1-gifts")
            app.cells.element(boundBy: 1).swipeRight()
            try shoot("1b-status-buttons")
            app.cells.element(boundBy: 1).staticTexts.firstMatch.tap()
            app.cells.firstMatch.tap()
            try shoot("2-gift-detail")
            app.navigationBars.buttons.firstMatch.tap()
            app.buttons["Neues Geschenk"].tap()
            try shoot("3-new-gift")
            app.buttons["Abbrechen"].tap()

            app.buttons["Personen"].tap()
            try shoot("4-people")
            app.cells.firstMatch.tap()
            try shoot("5-person-detail")

            app.buttons["Einstellungen"].tap()
            try shoot("6-settings")
            app.terminate()
        }
    }
}
