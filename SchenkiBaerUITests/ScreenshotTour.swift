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

            /// Adds a line to taps.txt, for taking frames from a screen recording.
            func logTap(_ name: String) throws {
                let tapsFile = URL(filePath: folder).appending(path: "taps.txt")
                let earlier = (try? String(contentsOf: tapsFile, encoding: .utf8)) ?? ""
                try (earlier + "\(name) \(Date().timeIntervalSince1970)\n").write(to: tapsFile, atomically: true, encoding: .utf8)
            }

            func shoot(_ name: String, after delay: TimeInterval = 1) throws {
                Thread.sleep(forTimeInterval: delay)
                let url = URL(filePath: folder).appending(path: "\(appearance)-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }

            try shoot("1-gifts")
            // Pull the list down and hold it there, to see the bear peek out.
            let top = app.cells.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            try logTap("\(appearance) pull")
            top.press(forDuration: 0.1, thenDragTo: top.withOffset(CGVector(dx: 0, dy: 700)), withVelocity: 160, thenHoldForDuration: 3)
            Thread.sleep(forTimeInterval: 1)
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

            app.buttons["Geschenke"].tap()
            let search = app.searchFields.firstMatch
            if !search.exists {
                app.swipeDown()
            }
            search.tap()
            search.typeText("ko")
            try shoot("6b-search-suggestions")
            search.typeText("xq")
            try logTap("\(appearance) shrug")
            Thread.sleep(forTimeInterval: 2.5)
            app.terminate()

            // Each status's animation on a gift without a photo. The tap times go to taps.txt, so frames can be
            // taken from a screen recording (`xcrun simctl io booted recordVideo`) made while the tour runs.
            app.launch()
            let cookbook = app.cells.containing(.staticText, identifier: "Kochbuch „Levante“").firstMatch
            var taps = ""
            for status in ["Bestellt", "In Arbeit", "Bereit", "Verschenkt", "Idee"] {
                cookbook.swipeRight()
                let button = app.buttons[status]
                XCTAssertTrue(button.waitForExistence(timeout: 2))
                // Wait for the buttons to finish sliding in, or the tap lands on a neighbor.
                Thread.sleep(forTimeInterval: 0.6)
                button.tap()
                taps += "\(appearance) \(status) \(Date().timeIntervalSince1970)\n"
                // Long enough for the bear's act at the bottom of the screen.
                Thread.sleep(forTimeInterval: 5.2)
            }
            let tapsFile = URL(filePath: folder).appending(path: "taps.txt")
            let earlier = (try? String(contentsOf: tapsFile, encoding: .utf8)) ?? ""
            try (earlier + taps).write(to: tapsFile, atomically: true, encoding: .utf8)
            app.terminate()

            // The bear cheering for a new gift, and handing over a given one on its page.
            app.launch()
            app.buttons["Neues Geschenk"].tap()
            app.textFields["Titel"].typeText("Teekanne")
            app.buttons["Sichern"].tap()
            try logTap("\(appearance) cheer")
            Thread.sleep(forTimeInterval: 3)
            app.cells.containing(.staticText, identifier: "Konzertkarten").firstMatch.tap()
            app.buttons["Status"].tap()
            app.buttons["Verschenkt"].tap()
            try logTap("\(appearance) giveAway")
            Thread.sleep(forTimeInterval: 3.5)
            app.terminate()

            app.launchArguments.append("-noSamples")
            app.launch()
            try logTap("\(appearance) no-gifts")
            try shoot("7-no-gifts")
            // Let the bear play its scene, then tap it (hidden from accessibility, so by position) to make it giggle.
            Thread.sleep(forTimeInterval: 6.5)
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.42)).tap()
            try logTap("\(appearance) giggle")
            Thread.sleep(forTimeInterval: 1.5)
            app.buttons["Personen"].tap()
            try logTap("\(appearance) no-people")
            try shoot("8-no-people")
            Thread.sleep(forTimeInterval: 10.5)
            app.terminate()
        }
    }

    /// The gift list's filter and sort menus and the sorted lists, and the gift form with a quantity. Skipped
    /// like the tour; run alone with `-only-testing:SchenkiBaerUITests/ScreenshotTour/testListOptions`.
    @MainActor
    func testListOptions() throws {
        guard let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOT_DIR to take screenshots.")
        }
        for appearance in ["dark", "light"] {
            let app = XCUIApplication()
            app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-appearance", appearance]
            app.launch()
            func shoot(_ name: String, after delay: TimeInterval = 1) throws {
                Thread.sleep(forTimeInterval: delay)
                let url = URL(filePath: folder).appending(path: "\(appearance)-options-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }

            XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 5))
            // A gift without a photo: the whole bear in its status's pose at the top of its page.
            app.cells.containing(.staticText, identifier: "Konzertkarten").firstMatch.tap()
            try shoot("0-detail-without-photo")
            app.navigationBars.buttons.firstMatch.tap()
            app.buttons["Filter"].tap()
            try shoot("1-filter-menu")
            app.buttons["Idee"].tap()
            try shoot("2-filter-without-ideas")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()
            try shoot("3-list-without-ideas")
            for status in ["Bestellt", "In Arbeit", "Bereit", "Verschenkt"] {
                app.buttons["Filter"].tap()
                app.buttons[status].tap()
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()
            }
            try shoot("4-nothing-selected", after: 2)
            app.buttons["Alle anzeigen"].tap()

            for (index, order) in ["Nächster Termin", "Person", "Anlass"].enumerated() {
                app.buttons["Sortieren"].tap()
                if index == 0 { try shoot("5-sort-menu") }
                app.buttons[order].tap()
                try shoot("\(6 + index)-sorted-by-\(order)")
            }
            app.buttons["Sortieren"].tap()
            try shoot("9-sort-menu-alphabetical")
            app.buttons["Z–A"].tap()
            try shoot("10-occasions-z-a")

            app.buttons["Neues Geschenk"].tap()
            app.textFields["Titel"].typeText("Socken")
            app.buttons["Anlass"].tap()
            app.buttons["Weihnachten"].tap()
            try shoot("11-form-christmas")
            app.swipeUp()
            app.staticTexts["Menge"].tap()
            app.buttons["3"].tap()
            try shoot("12-form-quantity")
            app.terminate()
        }
    }

    /// The reminder settings, switched on by a launch argument so iOS doesn't ask for permission. Skipped like
    /// the tour; run alone with `-only-testing:SchenkiBaerUITests/ScreenshotTour/testReminderSettings`.
    @MainActor
    func testReminderSettings() throws {
        guard let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOT_DIR to take screenshots.")
        }
        for appearance in ["dark", "light"] {
            let app = XCUIApplication()
            app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-appearance", appearance,
                                   "-remindersEnabled", "YES"]
            app.launch()
            func shoot(_ name: String) throws {
                Thread.sleep(forTimeInterval: 1)
                let url = URL(filePath: folder).appending(path: "\(appearance)-reminders-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }
            app.buttons["Einstellungen"].tap()
            try shoot("1-settings")
            app.staticTexts["Zeitpunkt"].tap()
            try shoot("2-lead-time")
            app.buttons["2 Wochen vorher"].tap()
            app.staticTexts["Anlässe"].firstMatch.tap()
            try shoot("3-occasions")
            app.swipeUp()
            try shoot("4-occasions-bottom")
            app.terminate()
        }
    }

    /// The scenes at the end of the gift and people lists. Skipped like the tour; run alone with
    /// `-only-testing:SchenkiBaerUITests/ScreenshotTour/testListEndScenes`.
    @MainActor
    func testListEndScenes() throws {
        guard let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOT_DIR to take screenshots.")
        }
        for appearance in ["dark", "light"] {
            let app = XCUIApplication()
            app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-appearance", appearance]
            app.launch()
            func shoot(_ name: String, after delay: TimeInterval = 1) throws {
                Thread.sleep(forTimeInterval: delay)
                let url = URL(filePath: folder).appending(path: "\(appearance)-scenes-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }
            XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 5))
            app.swipeUp()
            app.swipeUp()
            try shoot("1-gifts", after: 4)
            app.buttons["Personen"].tap()
            app.swipeUp()
            try shoot("2-people", after: 4)
            app.terminate()
        }
    }

    /// Both overviews as tiles (the launch arguments fix the layout, so the button can't switch it back here).
    /// Skipped like the tour; run alone with `-only-testing:SchenkiBaerUITests/ScreenshotTour/testLayouts`.
    @MainActor
    func testLayouts() throws {
        guard let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOT_DIR to take screenshots.")
        }
        for appearance in ["dark", "light"] {
            let app = XCUIApplication()
            app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-appearance", appearance,
                                   "-giftListLayout", "grid", "-personListLayout", "grid"]
            app.launch()
            func shoot(_ name: String, after delay: TimeInterval = 1.2) throws {
                Thread.sleep(forTimeInterval: delay)
                let url = URL(filePath: folder).appending(path: "\(appearance)-layout-\(name).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
            }
            XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 5))
            try shoot("1-gift-tiles")
            app.swipeUp()
            try shoot("2-gift-tiles-end", after: 3)
            app.buttons["Personen"].tap()
            try shoot("3-people-tiles")
            app.terminate()
        }
    }

    /// Every page of the what's-new slideshow. Skipped like the tour; run alone with
    /// `-only-testing:SchenkiBaerUITests/ScreenshotTour/testWhatsNew`.
    @MainActor
    func testWhatsNew() throws {
        guard let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOT_DIR to take screenshots.")
        }
        for appearance in ["dark", "light"] {
            let app = XCUIApplication()
            app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE", "-appearance", appearance, "-whatsNew"]
            app.launch()
            for page in 1...6 {
                Thread.sleep(forTimeInterval: 1.2)
                let url = URL(filePath: folder).appending(path: "\(appearance)-whatsnew-\(page).png")
                try XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
                if page < 6 { app.buttons["Weiter"].tap() }
            }
            XCTAssertTrue(app.buttons["Erinnerungen einschalten"].exists)
            app.buttons["Jetzt nicht"].tap()
            XCTAssertTrue(app.navigationBars["Geschenke"].waitForExistence(timeout: 3))
            app.terminate()
        }
    }
}
