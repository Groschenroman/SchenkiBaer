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

            func shoot(_ name: String, after delay: TimeInterval = 1) throws {
                Thread.sleep(forTimeInterval: delay)
                let url = URL(filePath: folder).appending(path: "\(appearance)-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }

            try shoot("1-gifts")
            app.cells.element(boundBy: 1).swipeRight()
            try shoot("1b-status-buttons")
            app.buttons["Verschenkt"].tap()
            try shoot("1c-given", after: 0.3)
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

            app.launchArguments.append("-noSamples")
            app.launch()
            try shoot("7-no-gifts")
            app.buttons["Personen"].tap()
            try shoot("8-no-people")
            app.terminate()
        }
    }
}
