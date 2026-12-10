import SwiftData
import UIKit
import UserNotifications

/// Keeps the scheduled reminders in step with the people, gifts and reminder settings. Called when the app
/// comes to the front or goes to the back, and when a reminder setting changes.
@MainActor
enum ReminderScheduler {
    private static let prefix = "reminder-"

    /// Whether the user has allowed notifications at all.
    static func isAllowed() async -> Bool {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        return status == .authorized || status == .provisional || status == .ephemeral
    }

    /// Asks iOS for permission (only the first time does iOS show its dialog) and turns reminders on if given.
    @discardableResult
    static func requestPermission() async -> Bool {
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        UserDefaults.standard.set(granted, forKey: ReminderSettings.enabledKey)
        return granted
    }

    /// Replaces the scheduled reminders with the ones that are due now.
    static func refresh(in context: ModelContext) async {
        let center = UNUserNotificationCenter.current()
        let scheduled = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: scheduled)

        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: ReminderSettings.enabledKey), await isAllowed() else { return }
        let leadDays = defaults.object(forKey: ReminderSettings.leadDaysKey) as? Int ?? ReminderSettings.defaultLeadDays
        let muted = ReminderSettings.decodeMuted(defaults.string(forKey: ReminderSettings.mutedKey) ?? "")
        let time = defaults.object(forKey: ReminderSettings.timeKey) as? Int ?? ReminderSettings.defaultTime

        let people = (try? context.fetch(FetchDescriptor<Person>())) ?? []
        let gifts = (try? context.fetch(FetchDescriptor<Gift>())) ?? []
        let events = ReminderPlanner.events(people: people, gifts: gifts)
        for reminder in ReminderPlanner.reminders(for: events, leadDays: leadDays, muted: muted, time: time) {
            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = reminder.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: reminder.fireDate, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: prefix + reminder.id, content: content, trigger: trigger))
        }
    }

    /// Opens the app's page in the iPhone's settings, where notifications can be allowed after all.
    static func openNotificationSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
