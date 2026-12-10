import Foundation
import SwiftData
import Testing
@testable import SchenkiBaer

@MainActor
struct GiftListLayoutTests {
    let context: ModelContext
    let anna = Person(name: "Anna", birthday: date(1990, 6, 1))
    let ben = Person(name: "Ben")

    init() throws {
        context = try makeContext()
        context.insert(anna)
        context.insert(ben)
    }

    /// A gift created on the given day of January 2026.
    func gift(_ title: String, day: Int, occasion: Occasion? = nil, for people: [Person] = [], status: GiftStatus = .idea) -> Gift {
        let gift = Gift(title: title, status: status, recipients: people)
        context.insert(gift)
        gift.createdAt = date(2026, 1, day)
        gift.occasion = occasion
        return gift
    }

    func titles(_ sections: [GiftSection]) -> [[String]] {
        sections.map { $0.entries.map(\.gift.title) }
    }

    func headings(_ sections: [GiftSection]) -> [String?] {
        sections.map(\.title)
    }

    @Test func createdIsNewestFirstWithoutHeadings() {
        let gifts = [gift("Alt", day: 1), gift("Neu", day: 3), gift("Mittel", day: 2)]
        let sections = GiftListLayout.sections(for: gifts, order: .created, descending: false)
        #expect(titles(sections) == [["Neu", "Mittel", "Alt"]])
        #expect(headings(sections) == [nil])
    }

    @Test func nextDatePutsTheSoonestFirstAndUndatedOrGivenGiftsLast() {
        let gifts = [
            gift("Ostern", day: 1, occasion: .easter),
            gift("Weihnachten", day: 2, occasion: .christmas),
            gift("Geburtstag Anna", day: 3, occasion: .birthday, for: [anna]),
            // Ben has no birthday saved, so this one has no date.
            gift("Geburtstag Ben", day: 4, occasion: .birthday, for: [ben]),
            gift("Ohne Anlass", day: 5),
            gift("Schon verschenkt", day: 6, occasion: .christmas, status: .given),
        ]
        let sections = GiftListLayout.sections(
            for: gifts, order: .nextDate, descending: false, now: date(2026, 3, 1), calendar: utcCalendar
        )
        #expect(titles(sections) == [
            ["Ostern", "Geburtstag Anna", "Weihnachten"],
            ["Schon verschenkt", "Ohne Anlass", "Geburtstag Ben"],
        ])
        #expect(headings(sections) == [nil, "Ohne anstehenden Termin"])
    }

    @Test func personGroupsByNameWithAGiftForTwoUnderBoth() {
        let gifts = [gift("Für beide", day: 1, for: [anna, ben]), gift("Für Ben", day: 2, for: [ben]), gift("Für niemanden", day: 3)]
        let aToZ = GiftListLayout.sections(for: gifts, order: .person, descending: false)
        #expect(headings(aToZ) == ["Anna", "Ben", "Ohne Person"])
        #expect(titles(aToZ) == [["Für beide"], ["Für Ben", "Für beide"], ["Für niemanden"]])
        // Every row has an identity of its own, even the gift shown twice.
        let ids = aToZ.flatMap { $0.entries.map(\.id) }
        #expect(Set(ids).count == ids.count)

        let zToA = GiftListLayout.sections(for: gifts, order: .person, descending: true)
        #expect(headings(zToA) == ["Ben", "Anna", "Ohne Person"])
    }

    @Test func occasionGroupsByTitleWithoutOccasionLast() {
        let gifts = [gift("Baum", day: 1, occasion: .christmas), gift("Torte", day: 2, occasion: .birthday), gift("Blumen", day: 3)]
        let aToZ = GiftListLayout.sections(for: gifts, order: .occasion, descending: false)
        #expect(headings(aToZ) == ["Geburtstag", "Weihnachten", "Ohne Anlass"])
        let zToA = GiftListLayout.sections(for: gifts, order: .occasion, descending: true)
        #expect(headings(zToA) == ["Weihnachten", "Geburtstag", "Ohne Anlass"])
    }

    @Test func hiddenStatusesRoundTripAndIgnoreUnknownValues() {
        let hidden: Set<GiftStatus> = [.given, .idea]
        #expect(HiddenStatuses.encode(hidden) == "idea,given")
        #expect(HiddenStatuses.decode("idea,given,somethingOld") == hidden)
        #expect(HiddenStatuses.decode("").isEmpty)
    }
}
