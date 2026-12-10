import Foundation
import SwiftData

/// How the gift list is sorted. Raw values are saved in `UserDefaults`, so never rename them.
nonisolated enum GiftSortOrder: String, CaseIterable, Identifiable {
    /// Newest first.
    case created
    /// The soonest due date first (see `Gift.due`); gifts without one follow, newest first.
    case nextDate
    /// Grouped by recipient, by name.
    case person
    /// Grouped by occasion, by name.
    case occasion

    static let storageKey = "giftSortOrder"
    /// `UserDefaults` key for sorting the groups Z–A instead of A–Z.
    static let descendingKey = "giftSortDescending"

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .created: "Zuletzt hinzugefügt"
        case .nextDate: "Nächster Termin"
        case .person: "Person"
        case .occasion: "Anlass"
        }
    }

    /// Whether the groups can go A–Z or Z–A.
    var isAlphabetical: Bool {
        self == .person || self == .occasion
    }
}

/// The statuses the user hid in the gift list's filter. The hidden ones are saved rather than the shown ones,
/// so a status added in a later version shows up.
nonisolated enum HiddenStatuses {
    static let storageKey = "hiddenGiftStatuses"

    static func decode(_ text: String) -> Set<GiftStatus> {
        Set(text.split(separator: ",").compactMap { GiftStatus(rawValue: String($0)) })
    }

    static func encode(_ statuses: Set<GiftStatus>) -> String {
        GiftStatus.allCases.filter(statuses.contains).map(\.rawValue).joined(separator: ",")
    }
}

/// A group of the gift list: one person's or one occasion's gifts, or all of them under no heading.
struct GiftSection: Identifiable {
    /// One gift in one section. A gift for two people appears in both their sections, so the rows need an
    /// identity of their own.
    struct Entry: Identifiable {
        let gift: Gift
        let id: String
    }

    let id: String
    let title: String?
    let entries: [Entry]

    init(id: String, title: String?, gifts: [Gift]) {
        self.id = id
        self.title = title
        entries = gifts.map { Entry(gift: $0, id: "\(id)/\($0.persistentModelID.hashValue)") }
    }
}

enum GiftListLayout {
    /// Splits `gifts` into the sections of the list for `order`. Within a section, gifts are newest first,
    /// except when sorted by date.
    static func sections(
        for gifts: [Gift], order: GiftSortOrder, descending: Bool,
        now: Date = .now, calendar: Calendar = .current
    ) -> [GiftSection] {
        let newestFirst = gifts.sorted { $0.createdAt > $1.createdAt }
        switch order {
        case .created:
            return [GiftSection(id: "all", title: nil, gifts: newestFirst)]

        case .nextDate:
            // Given gifts are done, so their date isn't one to look out for.
            let dates = Dictionary(uniqueKeysWithValues: newestFirst.compactMap { gift in
                gift.status == .given ? nil : gift.due(from: now, calendar: calendar).map { (gift.persistentModelID, $0.date) }
            })
            let dated = newestFirst.filter { dates[$0.persistentModelID] != nil }
                // Stable for equal dates, so those stay newest first.
                .enumerated()
                .sorted { lhs, rhs in
                    let left = dates[lhs.element.persistentModelID]!, right = dates[rhs.element.persistentModelID]!
                    return left != right ? left < right : lhs.offset < rhs.offset
                }
                .map(\.element)
            let undated = newestFirst.filter { dates[$0.persistentModelID] == nil }
            return [
                GiftSection(id: "dated", title: nil, gifts: dated),
                GiftSection(id: "undated", title: String(localized: "Ohne anstehenden Termin"), gifts: undated),
            ].filter { !$0.entries.isEmpty }

        case .person:
            var byPerson: [PersistentIdentifier: (person: Person, gifts: [Gift])] = [:]
            var nobody: [Gift] = []
            for gift in newestFirst {
                let recipients = gift.recipients ?? []
                if recipients.isEmpty { nobody.append(gift) }
                for person in recipients {
                    byPerson[person.persistentModelID, default: (person, [])].gifts.append(gift)
                }
            }
            let groups = byPerson.values.sorted { lhs, rhs in
                let order = lhs.person.name.localizedStandardCompare(rhs.person.name)
                return descending ? order == .orderedDescending : order == .orderedAscending
            }
            return groups.map { GiftSection(id: "person/\($0.person.persistentModelID.hashValue)", title: $0.person.name, gifts: $0.gifts) }
                + [GiftSection(id: "nobody", title: String(localized: "Ohne Person"), gifts: nobody)].filter { !$0.entries.isEmpty }

        case .occasion:
            let grouped = Dictionary(grouping: newestFirst.filter { $0.occasionChoice != nil }) { $0.occasionChoice!.title }
            let titles = grouped.keys.sorted { lhs, rhs in
                let order = lhs.localizedStandardCompare(rhs)
                return descending ? order == .orderedDescending : order == .orderedAscending
            }
            let none = newestFirst.filter { $0.occasionChoice == nil }
            return titles.map { GiftSection(id: "occasion/\($0)", title: $0, gifts: grouped[$0]!) }
                + [GiftSection(id: "none", title: String(localized: "Ohne Anlass"), gifts: none)].filter { !$0.entries.isEmpty }
        }
    }
}
