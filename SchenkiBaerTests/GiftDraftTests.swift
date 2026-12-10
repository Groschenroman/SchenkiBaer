import Foundation
import Testing
@testable import SchenkiBaer

@MainActor
struct GiftDraftTests {
    let german = Locale(identifier: "de_DE")

    @Test(arguments: [
        ("34", Decimal(34)),
        ("34,50", Decimal(string: "34.5")!),
        (" 1234,9 € ", Decimal(string: "1234.9")!),
        ("0", Decimal(0)),
    ])
    func parsesGermanPrices(input: String, expected: Decimal) {
        #expect(GiftDraft.parsePrice(input, locale: german) == expected)
    }

    @Test func parsesEnglishPrices() {
        #expect(GiftDraft.parsePrice("34.50", locale: Locale(identifier: "en_US")) == Decimal(string: "34.5"))
    }

    @Test(arguments: ["", "   ", "abc", "-3"])
    func rejectsInvalidPrices(input: String) {
        #expect(GiftDraft.parsePrice(input, locale: german) == nil)
    }

    @Test func priceTextRoundTrips() {
        let price = Decimal(string: "1234.5")!
        let text = GiftDraft.priceText(for: price, locale: german)
        #expect(text == "1234,5")
        #expect(GiftDraft.parsePrice(text, locale: german) == price)
    }

    @Test func cannotSaveWithoutTitleOrWithInvalidPrice() {
        var draft = GiftDraft()
        draft.title = "   "
        #expect(!draft.canSave)
        draft.title = "Buch"
        #expect(draft.canSave)
        draft.priceText = "abc"
        #expect(!draft.canSave)
    }

    @Test func applyCleansUpInput() {
        var draft = GiftDraft()
        draft.title = "  Buch "
        draft.urlString = "  "
        draft.occasionNote = "wird ignoriert"
        draft.priceText = "12,5"
        let gift = Gift(title: "")
        draft.apply(to: gift, locale: german)

        #expect(gift.title == "Buch")
        #expect(gift.urlString == nil)
        #expect(gift.occasion == nil)
        #expect(gift.occasionNote == nil)
        #expect(gift.price == Decimal(string: "12.5"))
        #expect(gift.giftDate == nil)
    }

    @Test func givingWithoutDateUsesToday() {
        var draft = GiftDraft()
        draft.title = "Buch"
        draft.status = .given
        let gift = Gift(title: "")
        draft.apply(to: gift)
        #expect(gift.giftDate.map { Calendar.current.isDateInToday($0) } == true)
    }

    @Test func draftRoundTripsThroughGift() {
        let gift = Gift(title: "Buch", status: .inProgress)
        gift.notes = "Hardcover"
        gift.urlString = "www.example.com"
        gift.price = Decimal(string: "19.99")
        gift.occasion = .other
        gift.occasionNote = "Abschied"
        gift.giftDate = date(2026, 5, 1)

        let draft = GiftDraft(gift: gift, locale: german)
        let copy = Gift(title: "")
        draft.apply(to: copy, locale: german)

        #expect(copy.title == gift.title)
        #expect(copy.notes == gift.notes)
        #expect(copy.urlString == gift.urlString)
        #expect(copy.price == gift.price)
        #expect(copy.status == gift.status)
        #expect(copy.occasionChoice == gift.occasionChoice)
        #expect(copy.occasionNote == gift.occasionNote)
        #expect(copy.giftDate == gift.giftDate)
        #expect(GiftDraft(gift: copy, locale: german) == draft)
    }

    @Test func newDraftCanStartWithRecipient() {
        let anna = Person(name: "Anna")
        #expect(GiftDraft(recipient: anna).recipients == [anna])
    }

    @Test func applySetsRecipientAndContributors() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let ben = Person(name: "Ben")
        let clara = Person(name: "Clara")
        [anna, ben, clara].forEach(context.insert)

        var draft = GiftDraft(recipient: anna)
        draft.title = "Konzertkarten"
        draft.contributors = [ben, clara]
        let gift = Gift(title: "")
        context.insert(gift)
        draft.apply(to: gift)

        #expect(gift.recipients == [anna])
        #expect(Set(gift.contributors ?? []) == [ben, clara])
        #expect(anna.giftsReceived?.contains(gift) == true)
        #expect(ben.contributedGifts?.contains(gift) == true)
        let reloaded = GiftDraft(gift: gift)
        #expect(reloaded.recipients == [anna])
        #expect(reloaded.contributors == [ben, clara])
    }

    @Test func recipientsAreNotAlsoContributors() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let ben = Person(name: "Ben")
        let clara = Person(name: "Clara")
        [anna, ben, clara].forEach(context.insert)

        var draft = GiftDraft(recipient: anna)
        draft.recipients.insert(ben)
        draft.title = "Fondue-Set"
        draft.contributors = [anna, ben, clara]
        let gift = Gift(title: "")
        context.insert(gift)
        draft.apply(to: gift)

        #expect(gift.recipients == [anna, ben])
        #expect(gift.contributors == [clara])
    }

    @Test func quantityOfOneIsStoredAsNoneAndThePriceIsPerPiece() throws {
        let context = try makeContext()
        let gift = Gift(title: "Socken")
        context.insert(gift)
        var draft = GiftDraft(gift: gift, locale: german)
        #expect(draft.quantity == 1)

        draft.quantity = 3
        draft.priceText = "12,90"
        draft.apply(to: gift, locale: german)
        #expect(gift.quantity == 3)
        #expect(gift.totalPrice == Decimal(string: "38.7"))
        #expect(GiftDraft(gift: gift, locale: german).quantity == 3)

        draft.quantity = 1
        draft.apply(to: gift, locale: german)
        #expect(gift.quantity == nil)
        #expect(gift.totalPrice == Decimal(string: "12.9"))
    }
}
