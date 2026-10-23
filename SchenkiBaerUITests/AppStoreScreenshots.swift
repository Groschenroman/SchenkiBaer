import XCTest

/// Takes the raw screenshots for the App Store, in German and English, with the showcase sample data.
/// Design/AppStore/compose.swift then frames them. Skipped unless an output folder is given; run it on the
/// largest iPhone, whose screenshots App Store Connect asks for:
/// `TEST_RUNNER_STORE_SCREENSHOT_DIR=/some/folder xcodebuild test … -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' -only-testing:SchenkiBaerUITests/AppStoreScreenshots`
final class AppStoreScreenshots: XCTestCase {
    private struct Language {
        let code: String
        let locale: String
        let tickets: String
        let starProjector: String
        let ready: String
        let anna: String
    }

    private let languages = [
        Language(code: "de", locale: "de_DE", tickets: "Konzertkarten", starProjector: "Sternenprojektor", ready: "Bereit", anna: "Anna Schmidt"),
        Language(code: "en", locale: "en_US", tickets: "Concert tickets", starProjector: "Star projector", ready: "Ready", anna: "Emma Walker"),
    ]

    @MainActor
    func testScreenshots() throws {
        guard let folder = ProcessInfo.processInfo.environment["STORE_SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_STORE_SCREENSHOT_DIR to take the App Store screenshots.")
        }
        for language in languages {
            func shoot(_ name: String, after delay: TimeInterval = 1.2) throws {
                Thread.sleep(forTimeInterval: delay)
                let url = URL(filePath: folder).appending(path: "\(language.code)-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }
            func launch(appearance: String) -> XCUIApplication {
                let app = XCUIApplication()
                // The bear's acts are held at the moment it blushes, eyes shut, for the status screenshot.
                app.launchArguments = ["-uiTesting", "-showcase", "-AppleLanguages", "(\(language.code))",
                                       "-AppleLocale", language.locale, "-appearance", appearance, "-freezeBearActs", "1.5"]
                app.launch()
                return app
            }

            var app = launch(appearance: "dark")
            try shoot("1-gifts", after: 2)

            app.cells.containing(.staticText, identifier: language.tickets).firstMatch.tap()
            try shoot("2-gift")
            app.navigationBars.buttons.firstMatch.tap()

            // The bear blushing for a gift that's ready, caught in the middle of its act.
            let projector = app.cells.containing(.staticText, identifier: language.starProjector).firstMatch
            projector.swipeRight()
            let ready = app.buttons[language.ready]
            XCTAssertTrue(ready.waitForExistence(timeout: 2))
            Thread.sleep(forTimeInterval: 0.6)
            ready.tap()
            try shoot("3-status", after: 1.2)
            Thread.sleep(forTimeInterval: 2)

            app.tabBars.buttons.element(boundBy: 1).tap()
            try shoot("4-people")

            app.cells.containing(.staticText, identifier: language.anna).firstMatch.tap()
            // Scrolled so the gifts she was given, year by year, show below her ideas.
            Thread.sleep(forTimeInterval: 1)
            let middle = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            middle.press(forDuration: 0.05, thenDragTo: middle.withOffset(CGVector(dx: 0, dy: -420)), withVelocity: .slow, thenHoldForDuration: 0.2)
            try shoot("5-person")
            app.terminate()

            app = launch(appearance: "light")
            try shoot("6-light", after: 2)
            app.terminate()
        }
    }
}
