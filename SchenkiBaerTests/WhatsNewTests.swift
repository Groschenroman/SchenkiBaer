import Foundation
import Testing
@testable import SchenkiBaer

@MainActor
struct WhatsNewTests {
    let defaults: UserDefaults

    init() {
        let name = "WhatsNewTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
    }

    @Test func showsOnceToPeopleWithDataFromBefore() {
        #expect(WhatsNew.isDue(hasData: true, defaults: defaults))
        // The slideshow marks itself seen when it appears.
        defaults.set(WhatsNew.version, forKey: WhatsNew.seenKey)
        #expect(!WhatsNew.isDue(hasData: true, defaults: defaults))
    }

    @Test func newUsersNeverSeeIt() {
        #expect(!WhatsNew.isDue(hasData: false, defaults: defaults))
        // Not even once they've added something.
        #expect(!WhatsNew.isDue(hasData: true, defaults: defaults))
    }

    @Test func remindersAreOfferedOnceForTheFirstBirthday() {
        #expect(!WhatsNew.reminderPromptIsDue(hasBirthday: false, defaults: defaults))
        #expect(WhatsNew.reminderPromptIsDue(hasBirthday: true, defaults: defaults))
        defaults.set(true, forKey: WhatsNew.reminderPromptKey)
        #expect(!WhatsNew.reminderPromptIsDue(hasBirthday: true, defaults: defaults))
    }

    @Test func notOfferedWhenRemindersAreOnAlready() {
        defaults.set(true, forKey: ReminderSettings.enabledKey)
        #expect(!WhatsNew.reminderPromptIsDue(hasBirthday: true, defaults: defaults))
    }
}
