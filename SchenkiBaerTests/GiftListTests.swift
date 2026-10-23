import Foundation
import Testing
@testable import SchenkiBaer

@MainActor
struct GiftListTests {
    @Test func statusFilter() {
        let gift = Gift(title: "Buch", status: .ordered)
        #expect(gift.matches(status: nil, searchText: ""))
        #expect(gift.matches(status: .ordered, searchText: ""))
        #expect(!gift.matches(status: .idea, searchText: ""))
    }

    @Test func searchIgnoresCaseAndAccents() {
        let gift = Gift(title: "Kochbuch „Levante“")
        #expect(gift.matches(status: nil, searchText: "kochbuch"))
        #expect(gift.matches(status: nil, searchText: "  levante "))
        #expect(!gift.matches(status: nil, searchText: "Schal"))

        let cafe = Gift(title: "Café-Gutschein")
        #expect(cafe.matches(status: nil, searchText: "cafe"))
    }

    @Test func searchFindsRecipientNotesAndOccasion() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna Schmidt")
        let gift = Gift(title: "Schal", recipients: [anna])
        gift.notes = "Lieblingsfarbe Grün"
        gift.occasion = .other
        gift.occasionNote = "Abschied"
        context.insert(gift)

        #expect(gift.matches(status: nil, searchText: "anna"))
        #expect(gift.matches(status: nil, searchText: "grün"))
        #expect(gift.matches(status: nil, searchText: "abschied"))
        #expect(!gift.matches(status: .given, searchText: "anna"))

        gift.recipients = [anna, Person(name: "Ben Wagner")]
        #expect(gift.matches(status: nil, searchText: "wagner"))
    }

    @Test func occasionText() {
        let gift = Gift(title: "Buch")
        #expect(gift.occasionText == nil)

        gift.occasion = .birthday
        let birthday = String(localized: Occasion.birthday.title)
        #expect(gift.occasionText == birthday)

        gift.occasionNote = "40."
        #expect(gift.occasionText == "\(birthday) · 40.")

        gift.occasion = .other
        gift.occasionNote = "Abschied"
        #expect(gift.occasionText == "Abschied")
    }

    @Test func assignableGiftsExcludeThePersonsOwnAndListUnassignedFirst() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let ben = Person(name: "Ben")
        let forAnna = Gift(title: "Schal", recipients: [anna])
        let forBen = Gift(title: "Konzertkarten", recipients: [ben])
        let forBoth = Gift(title: "Fondue-Set", recipients: [anna, ben])
        let unassigned = Gift(title: "Buch")
        [forAnna, forBen, forBoth, unassigned].forEach(context.insert)

        let result = Gift.assignable(to: anna, from: [forAnna, forBen, forBoth, unassigned])
        #expect(result.map(\.title) == ["Buch", "Konzertkarten"])
    }
}
