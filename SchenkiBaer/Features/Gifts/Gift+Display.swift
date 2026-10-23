import SwiftUI

extension Gift {
    /// The occasion with its free-text note, e.g. "Geburtstag · 40." or just "Abschied" for `.other`.
    var occasionText: String? {
        guard let choice = occasionChoice else { return nil }
        guard let note = occasionNote, !note.isEmpty else { return choice.title }
        return choice == .builtIn(.other) ? note : "\(choice.title) · \(note)"
    }

    /// The recipients, sorted by name.
    var sortedRecipients: [Person] {
        Person.sorted(recipients ?? [], by: .name)
    }

    /// E.g. "Anna Schmidt und Ben Wagner", or `nil` when the gift is for nobody yet.
    var recipientNames: String? {
        let names = sortedRecipients.map(\.name)
        return names.isEmpty ? nil : names.formatted(.list(type: .and))
    }

    var contributorNames: String? {
        let names = (contributors ?? []).map(\.name).sorted()
        return names.isEmpty ? nil : names.formatted(.list(type: .and))
    }

    /// Whether the gift shows up in the list for the given status filter and search text.
    func matches(status filter: GiftStatus?, searchText: String) -> Bool {
        if let filter, status != filter { return false }
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return true }
        return ([title, notes, occasionText ?? ""] + (recipients ?? []).map(\.name))
            .contains { $0.localizedStandardContains(query) }
    }
}

extension Gift {
    /// Gifts that can be assigned to `person`: all gifts not already theirs, the ones for nobody yet first.
    static func assignable(to person: Person, from gifts: [Gift]) -> [Gift] {
        let candidates = gifts.filter { !($0.recipients ?? []).contains(person) }
        return candidates.filter { ($0.recipients ?? []).isEmpty } + candidates.filter { !($0.recipients ?? []).isEmpty }
    }
}

extension GiftStatus {
    var label: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
        }
    }
}

/// Icon and title side by side with the given space between them.
struct SpacedLabelStyle: LabelStyle {
    var spacing: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: spacing) {
            configuration.icon
            configuration.title
        }
    }
}
