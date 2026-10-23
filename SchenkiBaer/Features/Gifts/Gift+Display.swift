import SwiftUI

extension Gift {
    /// The occasion with its free-text note, e.g. "Geburtstag · 40." or just "Abschied" for `.other`.
    var occasionText: String? {
        guard let choice = occasionChoice else { return nil }
        guard let note = occasionNote, !note.isEmpty else { return choice.title }
        return choice == .builtIn(.other) ? note : "\(choice.title) · \(note)"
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
        return [title, notes, recipient?.name ?? "", occasionText ?? ""]
            .contains { $0.localizedStandardContains(query) }
    }
}

extension Gift {
    /// Gifts that can be assigned to `person`: all gifts not already theirs, unassigned ones first.
    static func assignable(to person: Person, from gifts: [Gift]) -> [Gift] {
        let candidates = gifts.filter { $0.recipient != person }
        return candidates.filter { $0.recipient == nil } + candidates.filter { $0.recipient != nil }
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
