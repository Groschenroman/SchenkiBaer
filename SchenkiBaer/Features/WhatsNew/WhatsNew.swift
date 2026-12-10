import SwiftUI

/// When the what's-new slideshow shows: once, to people who already used an earlier version. New users start
/// in the app; they're asked about reminders once they've saved a birthday (see `reminderPromptIsDue`).
enum WhatsNew {
    /// The version whose news the slideshow tells. Raise it, and change the slides, for the next one.
    static let version = "1.1"
    /// `UserDefaults` key for the last version whose slideshow was seen (or skipped, for new users).
    static let seenKey = "whatsNewSeenVersion"
    /// `UserDefaults` key: whether the app has asked about reminders, in the slideshow or on its own.
    static let reminderPromptKey = "reminderPromptShown"

    /// Whether to show the slideshow at launch: not seen yet, and there's data from before. For a new user,
    /// marks it seen instead, so it never shows to them.
    @MainActor
    static func isDue(hasData: Bool, defaults: UserDefaults = .standard) -> Bool {
        #if DEBUG
        // UI tests see it only when asked to, with "-whatsNew".
        if CommandLine.arguments.contains("-uiTesting") {
            return CommandLine.arguments.contains("-whatsNew")
        }
        #endif
        guard defaults.string(forKey: seenKey) != version else { return false }
        guard hasData else {
            defaults.set(version, forKey: seenKey)
            return false
        }
        return true
    }

    /// Whether to offer reminders on their own: once someone has a birthday saved, if the app hasn't asked yet
    /// and reminders aren't on already.
    static func reminderPromptIsDue(hasBirthday: Bool, defaults: UserDefaults = .standard) -> Bool {
        #if DEBUG
        if CommandLine.arguments.contains("-uiTesting") { return false }
        #endif
        return hasBirthday
            && !defaults.bool(forKey: reminderPromptKey)
            && !defaults.bool(forKey: ReminderSettings.enabledKey)
    }
}
