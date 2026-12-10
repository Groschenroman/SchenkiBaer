import Foundation

/// The user's reminder choices, kept in `UserDefaults`.
nonisolated enum ReminderSettings {
    /// Off until the user turns reminders on and allows notifications.
    static let enabledKey = "remindersEnabled"
    static let leadDaysKey = "reminderLeadDays"
    /// The occasions (see `ReminderOccasion.key`) the user doesn't want reminders for, comma-separated.
    static let mutedKey = "mutedReminderOccasions"

    static let defaultLeadDays = 7
    /// The choices for how long before an occasion the reminder comes.
    static let leadDayChoices = [0, 1, 3, 7, 14, 28]
    /// The time of day reminders come at, in minutes after midnight.
    static let timeKey = "reminderTime"
    static let defaultTime = 10 * 60

    static func decodeMuted(_ text: String) -> Set<String> {
        Set(text.split(separator: ",").map(String.init))
    }

    static func encodeMuted(_ keys: Set<String>) -> String {
        keys.sorted().joined(separator: ",")
    }

    static func leadTitle(days: Int) -> LocalizedStringResource {
        switch days {
        case 0: "Am Tag selbst"
        case 7: "1 Woche vorher"
        case 14: "2 Wochen vorher"
        case 28: "4 Wochen vorher"
        default: "\(days) Tage vorher"
        }
    }
}

/// An occasion reminders can be switched on and off for: a built-in or custom one, or none, for gifts that
/// only have a date.
nonisolated enum ReminderOccasion: Hashable {
    case builtIn(Occasion)
    /// Keyed by when the occasion was added, which stays the same when it's renamed.
    case custom(name: String, createdAt: Date)
    case none

    var key: String {
        switch self {
        case .builtIn(let occasion): occasion.rawValue
        case .custom(_, let createdAt): "custom-\(Int(createdAt.timeIntervalSinceReferenceDate))"
        case .none: "none"
        }
    }
}

/// One day to be reminded of: someone's birthday, or an occasion with gifts not given yet.
nonisolated struct ReminderEvent: Equatable {
    /// Stays the same for the same birthday or occasion, so rescheduling replaces rather than repeats.
    let id: String
    /// The start of the day.
    let date: Date
    let occasion: ReminderOccasion
    let title: String
    /// What's ready or still open, e.g. "Noch offen: Wollschal, Kochbuch".
    let details: String
}

/// A reminder ready to schedule: when, and what it says.
nonisolated struct PlannedReminder: Equatable {
    let id: String
    let fireDate: DateComponents
    let title: String
    let body: String
}

enum ReminderPlanner {
    /// The birthdays of all `people`, and the dated occasions of `gifts` not given yet, from `now` on.
    /// Birthday gifts without a date of their own are part of their recipient's birthday.
    static func events(people: [Person], gifts: [Gift], now: Date = .now, calendar: Calendar = .current) -> [ReminderEvent] {
        let open = gifts.filter { $0.status != .given }
        var events: [ReminderEvent] = []

        for person in people {
            guard let birthday = person.nextBirthday(from: now, calendar: calendar) else { continue }
            let ideas = open.filter {
                ($0.recipients ?? []).contains(person) && $0.occasion == .birthday && $0.giftDate == nil
            }
            let details = ideas.isEmpty
                ? String(localized: "Noch keine Geschenkidee.")
                : String(localized: "Geschenkideen: \(ideas.map(\.title).formatted(.list(type: .and)))")
            events.append(ReminderEvent(
                id: "birthday-\(person.createdAt.timeIntervalSinceReferenceDate)",
                date: birthday,
                occasion: .builtIn(.birthday),
                title: String(localized: "Geburtstag von \(person.name)"),
                details: details
            ))
        }

        // Gifts with a date that isn't a recipient's birthday, grouped by day and occasion, so three presents
        // for Christmas make one reminder.
        var groups: [String: (date: Date, occasion: ReminderOccasion, title: String, gifts: [Gift])] = [:]
        for gift in open {
            guard let due = gift.due(from: now, calendar: calendar), due.source != .birthday else { continue }
            let day = calendar.startOfDay(for: due.date)
            guard day >= calendar.startOfDay(for: now) else { continue }
            let occasion: ReminderOccasion
            let title: String
            switch gift.occasionChoice {
            case .builtIn(let builtIn):
                occasion = .builtIn(builtIn)
                title = gift.occasionText ?? String(localized: builtIn.title)
            case .custom(let custom):
                occasion = .custom(name: custom.name, createdAt: custom.createdAt)
                title = custom.name
            case nil:
                occasion = .none
                title = gift.title
            }
            let key = "\(occasion.key)-\(Int(day.timeIntervalSinceReferenceDate))-\(occasion == .none ? gift.title : "")"
            groups[key, default: (day, occasion, title, [])].gifts.append(gift)
        }
        for (key, group) in groups {
            let titles = group.gifts.sorted { $0.createdAt < $1.createdAt }.map(\.title)
            events.append(ReminderEvent(
                id: "occasion-\(key)",
                date: group.date,
                occasion: group.occasion,
                title: group.title,
                details: group.occasion == .none
                    ? String(localized: "Das Geschenk ist noch nicht verschenkt.")
                    : String(localized: "Noch offen: \(titles.formatted(.list(type: .and)))")
            ))
        }
        return events.sorted { $0.date < $1.date }
    }

    /// The reminders for `events`, `leadDays` before each at `time` (minutes after midnight), leaving out muted
    /// occasions and reminders whose time has passed. At most `limit`, the soonest: iOS keeps only 64 pending
    /// notifications per app, and the rest get scheduled on a later launch.
    static func reminders(
        for events: [ReminderEvent], leadDays: Int, muted: Set<String>, time: Int = ReminderSettings.defaultTime,
        now: Date = .now, calendar: Calendar = .current, limit: Int = 60
    ) -> [PlannedReminder] {
        events
            .filter { !muted.contains($0.occasion.key) }
            .compactMap { event -> (Date, PlannedReminder)? in
                guard let day = calendar.date(byAdding: .day, value: -leadDays, to: event.date),
                      let fire = calendar.date(bySettingHour: time / 60, minute: time % 60, second: 0, of: day),
                      fire > now
                else { return nil }
                let when: String = switch leadDays {
                case 0: String(localized: "Heute")
                case 1: String(localized: "Morgen")
                default: String(localized: "In \(leadDays) Tagen")
                }
                return (fire, PlannedReminder(
                    id: event.id,
                    fireDate: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire),
                    title: event.title,
                    body: "\(when) · \(event.details)"
                ))
            }
            .sorted { $0.0 < $1.0 }
            .prefix(limit)
            .map(\.1)
    }
}
