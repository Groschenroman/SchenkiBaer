import Foundation

/// The order of occasions in menus: alphabetical, unless the user sorted them in "Anlässe verwalten".
/// Built-in occasions keep their order in `UserDefaults`, custom ones in `CustomOccasion.sortIndex`.
enum OccasionOrder {
    /// `UserDefaults` key for the built-in occasions' raw values, comma-separated, in the user's order.
    static let storageKey = "builtInOccasionOrder"

    static func decode(_ text: String) -> [String] {
        text.split(separator: ",").map(String.init)
    }

    static func encode(_ rawValues: [String]) -> String {
        rawValues.joined(separator: ",")
    }

    /// Items with a position come first, in that order. The rest follow alphabetically.
    static func arrange<Item>(_ items: [Item], position: (Item) -> Int?, title: (Item) -> String) -> [Item] {
        items.sorted { lhs, rhs in
            switch (position(lhs), position(rhs)) {
            case let (left?, right?): left < right
            case (.some, nil): true
            case (nil, .some): false
            case (nil, nil): title(lhs).localizedStandardCompare(title(rhs)) == .orderedAscending
            }
        }
    }

    static func builtIn(in category: Occasion.Category, savedOrder: [String]) -> [Occasion] {
        arrange(
            Occasion.allCases.filter { $0.category == category },
            position: { savedOrder.firstIndex(of: $0.rawValue) },
            title: { String(localized: $0.title) }
        )
    }

    static func custom(_ occasions: [CustomOccasion]) -> [CustomOccasion] {
        arrange(occasions, position: \.sortIndex, title: \.name)
    }

    /// The saved order after the user moved items within one group. Other groups keep their saved order.
    static func savedOrder(afterMoving group: [Occasion], in savedOrder: [String]) -> [String] {
        let rawValues = group.map(\.rawValue)
        return rawValues + savedOrder.filter { !rawValues.contains($0) }
    }
}
