import XCTest

/// Takes the raw screenshots for the App Store, in German and English, with the showcase sample data.
/// Design/AppStore/compose.swift then frames them. Skipped unless an output folder is given; run it on the
/// largest iPhone, whose screenshots App Store Connect asks for:
/// `TEST_RUNNER_STORE_SCREENSHOT_DIR=/some/folder xcodebuild test … -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' -only-testing:SchenkiBaerUITests/AppStoreScreenshots`
final class AppStoreScreenshots: XCTestCase {
    private struct Language {
        let code: String
        let locale: String
        let book: String
        let teapot: String
        let anna: String
        let escapeRoom: String
    }

    private let languages = [
        Language(code: "de", locale: "de_DE", book: "Buch: „Beautiful Trouble“", teapot: "Teekanne aus Ton", anna: "Anna Schmidt",
                 escapeRoom: "Escape Room „Babylon Berlin“"),
        Language(code: "en", locale: "en_US", book: "Book: \u{201C}Beautiful Trouble\u{201D}", teapot: "Clay teapot", anna: "Emma Walker",
                 escapeRoom: "Escape room \u{201C}Babylon Berlin\u{201D}"),
    ]

    /// The sample gifts' photos, next to this file's folder in the repository (see Design/AppStore/README.md).
    private let photos = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: "Design/AppStore/Photos").path()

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
            func launch(appearance: String, extra: [String] = []) -> XCUIApplication {
                let app = XCUIApplication()
                app.launchArguments = ["-uiTesting", "-showcase", "-showcasePhotos", photos, "-AppleLanguages",
                                       "(\(language.code))", "-AppleLocale", language.locale, "-appearance", appearance] + extra
                app.launch()
                return app
            }

            var app = launch(appearance: "dark")
            try shoot("1-gifts", after: 2)

            app.cells.containing(.staticText, identifier: language.book).firstMatch.tap()
            try shoot("2-gift")
            app.navigationBars.buttons.firstMatch.tap()
            Thread.sleep(forTimeInterval: 0.8)

            // A gift for two people, given together with two more.
            app.cells.containing(.staticText, identifier: language.escapeRoom).firstMatch.tap()
            try shoot("7-together")
            app.navigationBars.buttons.firstMatch.tap()
            Thread.sleep(forTimeInterval: 0.8)

            app.tabBars.buttons.element(boundBy: 1).tap()
            try shoot("4-people")

            app.cells.containing(.staticText, identifier: language.anna).firstMatch.tap()
            // Scrolled so the gifts she was given, year by year, show below her ideas.
            Thread.sleep(forTimeInterval: 1)
            let middle = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            middle.press(forDuration: 0.05, thenDragTo: middle.withOffset(CGVector(dx: 0, dy: -420)), withVelocity: .slow, thenHoldForDuration: 0.2)
            try shoot("5-person")
            app.terminate()

            // A card swiped right, its status buttons showing, and the bear blushing below, held at that moment.
            app = launch(appearance: "dark", extra: ["-showcaseBlushingBear", "1.0"])
            Thread.sleep(forTimeInterval: 1.5)
            app.cells.containing(.staticText, identifier: language.teapot).firstMatch.swipeRight()
            try shoot("3-status", after: 1)
            app.terminate()

            app = launch(appearance: "light")
            try shoot("6-light", after: 2)
            app.terminate()
        }
    }
}
