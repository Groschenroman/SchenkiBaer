import Foundation

nonisolated enum PersonSortOrder: String, CaseIterable, Identifiable {
    case name
    case nextBirthday

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .name: "Name"
        case .nextBirthday: "Nächster Geburtstag"
        }
    }
}

extension Person {
    /// Up to two initials for the avatar, e.g. "AS" for "Anna Schmidt".
    var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map { String($0).uppercased() }
            .joined()
    }

    /// The birthday as text, without the year when it's unknown.
    var birthdayText: String? {
        guard let birthday else { return nil }
        return birthdayHasYear()
            ? birthday.formatted(.dateTime.day().month(.wide).year())
            : birthday.formatted(.dateTime.day().month(.wide))
    }

    /// E.g. "Heute", "Morgen" or "in 12 Tagen".
    func nextBirthdayText(from date: Date = .now, calendar: Calendar = .current) -> String? {
        guard let days = daysUntilNextBirthday(from: date, calendar: calendar) else { return nil }
        switch days {
        case 0: return String(localized: "Heute")
        case 1: return String(localized: "Morgen")
        default: return String(localized: "in \(days) Tagen")
        }
    }

    /// Whether the birthday is today or within the next week, when the bear puts on its party hat.
    func hasBirthdaySoon(from date: Date = .now, calendar: Calendar = .current) -> Bool {
        guard let days = daysUntilNextBirthday(from: date, calendar: calendar) else { return false }
        return days <= 7
    }

    func matches(searchText: String) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return true }
        return [name, city, notes].contains { $0.localizedStandardContains(query) }
    }

    /// Sorts by name, or by the upcoming birthday with people without a birthday last (then by name).
    static func sorted(
        _ people: [Person], by order: PersonSortOrder, from date: Date = .now, calendar: Calendar = .current
    ) -> [Person] {
        people.sorted { lhs, rhs in
            if order == .nextBirthday {
                let left = lhs.daysUntilNextBirthday(from: date, calendar: calendar) ?? .max
                let right = rhs.daysUntilNextBirthday(from: date, calendar: calendar) ?? .max
                if left != right { return left < right }
            }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }
}
