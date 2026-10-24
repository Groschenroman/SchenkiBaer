import Foundation
import SwiftData

/// Every person's avatar gets a color of its own: a random hue, as far as possible from the others' hues.
enum AvatarHues {
    /// A random hue for a new avatar: of a few random ones, the one furthest from all of `hues`.
    static func fresh(avoiding hues: [Double]) -> Double {
        let candidates = (0..<12).map { _ in Double.random(in: 0..<1) }
        return candidates.max { distance($0, to: hues) < distance($1, to: hues) }!
    }

    /// A hue for a person who's about to be added, apart from the people already there.
    static func fresh(in context: ModelContext) -> Double {
        let people = (try? context.fetch(FetchDescriptor<Person>())) ?? []
        return fresh(avoiding: people.compactMap(\.avatarHue))
    }

    /// Gives everyone without an avatar color one; people from before avatars had colors have none. Cheap once
    /// done: then everyone has one.
    static func assignMissing(in context: ModelContext) {
        guard let people = try? context.fetch(FetchDescriptor<Person>(sortBy: [SortDescriptor(\.createdAt)])) else { return }
        var hues = people.compactMap(\.avatarHue)
        var assigned = false
        for person in people where person.avatarHue == nil {
            let hue = fresh(avoiding: hues)
            person.avatarHue = hue
            hues.append(hue)
            assigned = true
        }
        if assigned {
            try? context.save()
        }
    }

    /// How far `hue` is from the nearest of `hues`, round the color wheel.
    private static func distance(_ hue: Double, to hues: [Double]) -> Double {
        hues.map { other in
            let apart = abs(hue - other)
            return min(apart, 1 - apart)
        }.min() ?? 1
    }
}
