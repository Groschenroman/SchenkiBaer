import Foundation
import SwiftData
import Testing
@testable import DenkGeschenk

@MainActor
struct GiftTests {
    @Test func newGiftIsAnIdea() {
        #expect(Gift(title: "Buch").status == .idea)
    }

    @Test func givingSetsGiftDateWhenEmpty() {
        let gift = Gift(title: "Buch")
        gift.status = .given
        #expect(gift.giftDate != nil)
    }

    @Test func givingKeepsExistingGiftDate() {
        let gift = Gift(title: "Buch")
        gift.giftDate = date(2024, 12, 24)
        gift.status = .given
        #expect(gift.giftDate == date(2024, 12, 24))
    }

    @Test func unknownStoredStatusFallsBackToIdea() {
        let gift = Gift(title: "Buch")
        gift.statusRaw = "something-old"
        #expect(gift.status == .idea)
    }

    @Test func oldBoughtStatusBecomesOrdered() {
        let gift = Gift(title: "Buch")
        gift.statusRaw = "bought"
        #expect(gift.status == .ordered)
    }

    @Test func occasionRoundTrips() {
        let gift = Gift(title: "Buch")
        #expect(gift.occasion == nil)
        gift.occasion = .wedding
        #expect(gift.occasionRaw == "wedding")
        gift.occasion = nil
        #expect(gift.occasionRaw == nil)
    }

    @Test(arguments: [
        ("www.example.com/buch", "https://www.example.com/buch"),
        ("http://example.com", "http://example.com"),
        ("  example.de  ", "https://example.de"),
    ])
    func urlAddsSchemeWhenMissing(input: String, expected: String) {
        let gift = Gift(title: "Buch")
        gift.urlString = input
        #expect(gift.url?.absoluteString == expected)
    }

    @Test(arguments: [nil, "", "   ", "kein link"])
    func urlIsNilForInvalidInput(input: String?) {
        let gift = Gift(title: "Buch")
        gift.urlString = input
        #expect(gift.url == nil)
    }
}
