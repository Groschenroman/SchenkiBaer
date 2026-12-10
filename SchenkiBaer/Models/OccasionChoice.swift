import Foundation
import SwiftData

/// A gift's occasion: one of the built-in ones or one the user added.
nonisolated enum OccasionChoice: Hashable {
    case builtIn(Occasion)
    case custom(CustomOccasion)

    var title: String {
        switch self {
        case .builtIn(let occasion): String(localized: occasion.title)
        case .custom(let occasion): occasion.name
        }
    }

    /// The built-in or custom occasion called `name`, ignoring case, so the user doesn't create duplicates.
    static func existing(named name: String, among custom: [CustomOccasion]) -> OccasionChoice? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        func matches(_ title: String) -> Bool {
            title.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        if let occasion = Occasion.allCases.first(where: { matches(String(localized: $0.title)) }) {
            return .builtIn(occasion)
        }
        return custom.first { matches($0.name) }.map(OccasionChoice.custom)
    }

    /// The occasion called `name`, adding a custom one to `context` if none exists yet. `nil` for an empty name.
    @MainActor
    static func findOrAdd(named name: String, among custom: [CustomOccasion], in context: ModelContext) -> OccasionChoice? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        if let existing = existing(named: name, among: custom) {
            return existing
        }
        let occasion = CustomOccasion(name: name)
        context.insert(occasion)
        return .custom(occasion)
    }
}

extension OccasionChoice {
    /// The built-in occasion, or `nil` for a custom one.
    var builtIn: Occasion? {
        if case .builtIn(let occasion) = self { occasion } else { nil }
    }
}
