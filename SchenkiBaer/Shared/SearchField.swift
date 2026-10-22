import SwiftUI

/// Completions for a search field: the entries in which a word starts with what's been typed so far.
nonisolated enum SearchCompletion {
    static func suggestions(for query: String, from candidates: [String], limit: Int = 5) -> [String] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return [] }
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive, .anchored]
        var seen = Set<String>()
        let matches = candidates.filter { candidate in
            // Nothing left to complete when it's already typed in full.
            guard candidate.compare(query, options: [.caseInsensitive, .diacriticInsensitive]) != .orderedSame,
                  seen.insert(candidate.lowercased()).inserted else { return false }
            // Words are split at anything but letters and digits, so quotes and hyphens don't get in the way.
            // The whole entry is checked too, for queries of several words like "anna sch".
            return candidate.range(of: query, options: options) != nil
                || candidate.components(separatedBy: CharacterSet.alphanumerics.inverted)
                    .contains { $0.range(of: query, options: options) != nil }
        }
        // Entries that start with the typed text come first.
        let (starting, others) = matches.reduce(into: ([String](), [String]())) { result, candidate in
            if candidate.range(of: query, options: options) != nil {
                result.0.append(candidate)
            } else {
                result.1.append(candidate)
            }
        }
        let sorted = starting.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
            + others.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        return Array(sorted.prefix(limit))
    }
}

extension View {
    /// A search field without autocorrect that offers completions from `candidates` while typing.
    func completingSearch(text: Binding<String>, prompt: LocalizedStringKey, candidates: [String]) -> some View {
        searchable(text: text, prompt: prompt)
            .searchSuggestions {
                ForEach(SearchCompletion.suggestions(for: text.wrappedValue, from: candidates), id: \.self) { suggestion in
                    Text(suggestion)
                        .searchCompletion(suggestion)
                }
            }
            .autocorrectionDisabled()
    }
}
