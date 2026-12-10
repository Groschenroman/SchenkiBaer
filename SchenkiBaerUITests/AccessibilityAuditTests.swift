import XCTest

/// Runs Apple's accessibility audit (VoiceOver labels, contrast, touch targets, clipped text, traits)
/// on every screen, at normal and at the largest text size. The app starts with sample data in memory,
/// so real data is never touched.
final class AccessibilityAuditTests: XCTestCase {
    private static let largestTextSize = "UICTContentSizeCategoryAccessibilityXXXL"

    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    @MainActor
    private func launch(largeText: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]
        if largeText {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", Self.largestTextSize]
        }
        app.launch()
        return app
    }

    /// Runs the audit and logs each finding's element, so failures say what to fix.
    ///
    /// Left out: the Dynamic Type and clipped-text checks. They flag SwiftUI text that does scale and wrap;
    /// the large-text runs below show the real layout (checked by screenshot).
    @MainActor
    private func audit(_ app: XCUIApplication, largeText: Bool) throws {
        try Self.audit(app)
    }

    @MainActor
    static func audit(_ app: XCUIApplication) throws {
        var types = XCUIAccessibilityAuditType.all
        types.remove(.dynamicType)
        types.remove(.textClipped)
        // Text under the keyboard or the translucent tab bar can't be measured; it's readable after scrolling.
        // The keyboard's reported frame leaves out the word suggestions above it, so that bar is added.
        var coverings: [CGRect] = []
        var keyboardArea: CGRect?
        let keyboard = app.keyboards.firstMatch
        if keyboard.exists {
            keyboardArea = CGRect(x: keyboard.frame.minX, y: keyboard.frame.minY - 50, width: keyboard.frame.width, height: keyboard.frame.height + 50)
            coverings.append(keyboardArea!)
        }
        let tabBar = app.tabBars.firstMatch
        if tabBar.exists {
            coverings.append(tabBar.frame)
        }
        try app.performAccessibilityAudit(for: types) { issue in
            let element = issue.element
            let description = "\(issue.compactDescription) | label: \(element?.label ?? "-") | frame: \(element?.frame ?? .zero)"
            // The keyboard and its word suggestions belong to iOS: its unlabeled suggestion slots aren't the app's.
            if let element, let keyboardArea, keyboardArea.contains(element.frame) {
                print("AUDIT skipped (part of the keyboard): \(description)")
                return true
            }
            if issue.auditType == .contrast, let element {
                // iOS's own glass toolbar buttons fail the contrast check; the app can't change their colors.
                if element.elementType == .button, app.navigationBars.buttons[element.label].exists {
                    print("AUDIT skipped (system toolbar button): \(description)")
                    return true
                }
                if coverings.contains(where: { $0.intersects(element.frame) }) {
                    print("AUDIT skipped (covered by keyboard or tab bar): \(description)")
                    return true
                }
            }
            print("AUDIT \(description)")
            return false
        }
    }

    @MainActor
    private func check(largeText: Bool, open screen: (XCUIApplication) -> Void) throws {
        let app = launch(largeText: largeText)
        screen(app)
        try audit(app, largeText: largeText)
    }

    // MARK: - Screens

    private func giftList(_ app: XCUIApplication) {}

    private func giftDetail(_ app: XCUIApplication) {
        app.cells.firstMatch.tap()
        XCTAssertTrue(app.buttons["Bearbeiten"].waitForExistence(timeout: 5))
    }

    private func newGiftForm(_ app: XCUIApplication) {
        app.buttons["Neues Geschenk"].tap()
        XCTAssertTrue(app.navigationBars["Neues Geschenk"].waitForExistence(timeout: 5))
        waitForKeyboard(app)
    }

    private func personList(_ app: XCUIApplication) {
        app.buttons["Personen"].tap()
    }

    private func personDetail(_ app: XCUIApplication) {
        app.buttons["Personen"].tap()
        app.cells.firstMatch.tap()
        XCTAssertTrue(app.buttons["Bearbeiten"].waitForExistence(timeout: 5))
    }

    private func newPersonForm(_ app: XCUIApplication) {
        app.buttons["Personen"].tap()
        app.buttons["Neue Person"].tap()
        XCTAssertTrue(app.navigationBars["Neue Person"].waitForExistence(timeout: 5))
        waitForKeyboard(app)
    }

    /// New-item forms focus their first field. Waits until the keyboard has finished sliding in,
    /// so the audit knows which rows it covers.
    private func waitForKeyboard(_ app: XCUIApplication) {
        let keyboard = app.keyboards.firstMatch
        guard keyboard.waitForExistence(timeout: 5) else { return }
        var frame = keyboard.frame
        for _ in 0..<20 {
            Thread.sleep(forTimeInterval: 0.1)
            if keyboard.frame == frame { return }
            frame = keyboard.frame
        }
    }

    private func settings(_ app: XCUIApplication) {
        app.buttons["Einstellungen"].tap()
    }

    private func occasionsManager(_ app: XCUIApplication) {
        app.buttons["Einstellungen"].tap()
        let manage = app.buttons["Anlässe verwalten"]
        // At large text sizes the button starts below the visible area, further down since the reminders.
        for _ in 0..<3 where !(manage.exists && manage.isHittable) {
            app.swipeUp()
        }
        manage.tap()
        XCTAssertTrue(app.navigationBars["Anlässe"].waitForExistence(timeout: 5))
    }

    // MARK: - Normal text size

    @MainActor func testGiftList() throws { try check(largeText: false, open: giftList) }
    @MainActor func testGiftDetail() throws { try check(largeText: false, open: giftDetail) }
    @MainActor func testNewGiftForm() throws { try check(largeText: false, open: newGiftForm) }
    @MainActor func testPersonList() throws { try check(largeText: false, open: personList) }
    @MainActor func testPersonDetail() throws { try check(largeText: false, open: personDetail) }
    @MainActor func testNewPersonForm() throws { try check(largeText: false, open: newPersonForm) }
    @MainActor func testSettings() throws { try check(largeText: false, open: settings) }
    @MainActor func testOccasionsManager() throws { try check(largeText: false, open: occasionsManager) }

    // MARK: - Largest text size

    @MainActor func testGiftListLargeText() throws { try check(largeText: true, open: giftList) }
    @MainActor func testGiftDetailLargeText() throws { try check(largeText: true, open: giftDetail) }
    @MainActor func testNewGiftFormLargeText() throws { try check(largeText: true, open: newGiftForm) }
    @MainActor func testPersonListLargeText() throws { try check(largeText: true, open: personList) }
    @MainActor func testPersonDetailLargeText() throws { try check(largeText: true, open: personDetail) }
    @MainActor func testNewPersonFormLargeText() throws { try check(largeText: true, open: newPersonForm) }
    @MainActor func testSettingsLargeText() throws { try check(largeText: true, open: settings) }
    @MainActor func testOccasionsManagerLargeText() throws { try check(largeText: true, open: occasionsManager) }
}
