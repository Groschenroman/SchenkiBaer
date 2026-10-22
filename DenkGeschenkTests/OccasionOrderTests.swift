import Foundation
import SwiftData
import Testing
@testable import DenkGeschenk

@MainActor
struct OccasionOrderTests {
    @Test func alphabeticalWithoutPositions() {
        let titles = ["Prüfung", "Danksagung", "Schuleinführung", "Bar/Bat Mizwa", "Einzug"]
        let sorted = OccasionOrder.arrange(titles, position: { _ in nil }, title: { $0 })
        #expect(sorted == ["Bar/Bat Mizwa", "Danksagung", "Einzug", "Prüfung", "Schuleinführung"])
    }

    @Test func positionedItemsFirstThenTheRestAlphabetically() {
        let positions = ["Ostern": 0, "Weihnachten": 1]
        let sorted = OccasionOrder.arrange(
            ["Chanukka", "Weihnachten", "Newroz", "Ostern"],
            position: { positions[$0] },
            title: { $0 }
        )
        #expect(sorted == ["Ostern", "Weihnachten", "Chanukka", "Newroz"])
    }

    @Test func builtInOccasionsFollowTheSavedOrder() {
        let saved = ["newroz", "easter"]
        let holidays = OccasionOrder.builtIn(in: .holiday, savedOrder: saved)
        #expect(Array(holidays.prefix(2)) == [.newroz, .easter])
        #expect(Set(holidays) == Set(Occasion.allCases.filter { $0.category == .holiday }))
    }

    @Test func movingOneGroupKeepsTheOtherGroupsOrder() {
        let saved = ["birthday", "wedding", "newroz", "easter"]
        let result = OccasionOrder.savedOrder(afterMoving: [.easter, .newroz], in: saved)
        #expect(result == ["easter", "newroz", "birthday", "wedding"])
    }

    @Test func savedOrderRoundTrips() {
        let order = ["birthday", "thanks", "exam"]
        #expect(OccasionOrder.decode(OccasionOrder.encode(order)) == order)
        #expect(OccasionOrder.decode("").isEmpty)
    }

    @Test func customOccasionsUseSortIndexThenName() throws {
        let context = try makeContext()
        let diwali = CustomOccasion(name: "Diwali")
        let retirement = CustomOccasion(name: "Ruhestand")
        let farewell = CustomOccasion(name: "Abschied")
        [diwali, retirement, farewell].forEach(context.insert)

        #expect(OccasionOrder.custom([diwali, retirement, farewell]).map(\.name) == ["Abschied", "Diwali", "Ruhestand"])

        retirement.sortIndex = 0
        #expect(OccasionOrder.custom([diwali, retirement, farewell]).map(\.name) == ["Ruhestand", "Abschied", "Diwali"])
    }
}
