import SwiftUI
import Testing
@testable import SchenkiBaer

@MainActor
struct AppearanceTests {
    @Test func darkIsTheDefault() {
        #expect(Appearance.default == .dark)
        #expect(Appearance.default.colorScheme == .dark)
    }

    @Test func automaticFollowsTheSystem() {
        #expect(Appearance.light.colorScheme == .light)
        #expect(Appearance.automatic.colorScheme == nil)
    }
}
