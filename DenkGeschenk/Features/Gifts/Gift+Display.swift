import SwiftUI

extension Gift {
    /// The occasion with its free-text note, e.g. "Geburtstag · 40." or just "Einweihungsfeier" for `.other`.
    var occasionText: String? {
        guard let occasion else { return nil }
        let title = String(localized: occasion.title)
        guard let note = occasionNote, !note.isEmpty else { return title }
        return occasion == .other ? note : "\(title) · \(note)"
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

extension GiftStatus {
    var label: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
        }
    }
}
