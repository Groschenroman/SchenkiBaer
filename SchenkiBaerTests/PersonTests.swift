import Foundation
import SwiftData
import Testing
@testable import SchenkiBaer

@MainActor
struct PersonTests {
    @Test func recipientsUpdateGiftsReceived() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let ben = Person(name: "Ben")
        let gift = Gift(title: "Fondue-Set")
        [anna, ben].forEach(context.insert)
        context.insert(gift)

        gift.recipients = [anna, ben]

        #expect(anna.giftsReceived?.contains(gift) == true)
        #expect(ben.giftsReceived?.contains(gift) == true)
    }

    @Test func oldSingleRecipientMovesIntoRecipients() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let gift = Gift(title: "Buch")
        context.insert(anna)
        context.insert(gift)
        gift.legacyRecipient = anna

        LegacyRecipients.move(in: context)

        #expect(gift.recipients == [anna])
        #expect(gift.legacyRecipient == nil)
        #expect(anna.giftsReceived == [gift])
    }

    @Test func contributorsUpdateContributedGifts() throws {
        let context = try makeContext()
        let ben = Person(name: "Ben")
        let clara = Person(name: "Clara")
        let gift = Gift(title: "Konzertkarten")
        [ben, clara].forEach(context.insert)
        context.insert(gift)

        gift.contributors = [ben, clara]

        #expect(ben.contributedGifts?.contains(gift) == true)
        #expect(clara.contributedGifts?.contains(gift) == true)
    }

    @Test func deletingPersonKeepsTheirGifts() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let gift = Gift(title: "Buch", recipients: [anna])
        context.insert(anna)
        context.insert(gift)
        try context.save()

        context.delete(anna)
        try context.save()

        let gifts = try context.fetch(FetchDescriptor<Gift>())
        #expect(gifts.count == 1)
        #expect(gifts.first?.recipients?.isEmpty == true)
    }

    @Test func givenGiftsAreGroupedByYearNewestFirst() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        context.insert(anna)
        let gifts = [
            ("Schal", date(2024, 12, 24)),
            ("Buch", date(2025, 3, 14)),
            ("Tasse", date(2025, 12, 24)),
        ].map { title, day in
            let gift = Gift(title: title, status: .given, recipients: [anna])
            gift.giftDate = day
            return gift
        }
        gifts.forEach(context.insert)
        context.insert(Gift(title: "Noch eine Idee", recipients: [anna]))

        let byYear = anna.givenGiftsByYear

        #expect(byYear.map(\.year) == [2025, 2024])
        #expect(byYear[0].gifts.map(\.title) == ["Tasse", "Buch"])
        #expect(byYear[1].gifts.map(\.title) == ["Schal"])
    }

    @Test func openGiftsExcludeGivenOnes() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        context.insert(anna)
        context.insert(Gift(title: "Idee", recipients: [anna]))
        context.insert(Gift(title: "Bestellt", status: .ordered, recipients: [anna]))
        context.insert(Gift(title: "Verschenkt", status: .given, recipients: [anna]))

        #expect(Set(anna.openGifts.map(\.title)) == ["Idee", "Bestellt"])
    }

    @Test func nextBirthdayLaterThisYear() {
        let person = Person(name: "Anna", birthday: date(1990, 11, 2))
        #expect(person.nextBirthday(from: date(2026, 10, 22), calendar: utcCalendar) == date(2026, 11, 2))
    }

    @Test func nextBirthdayAlreadyPassedThisYear() {
        let person = Person(name: "Anna", birthday: date(1990, 3, 14))
        #expect(person.nextBirthday(from: date(2026, 10, 22), calendar: utcCalendar) == date(2027, 3, 14))
    }

    @Test func nextBirthdayIsTodayOnTheBirthday() {
        let person = Person(name: "Anna", birthday: date(1990, 10, 22))
        let noon = date(2026, 10, 22).addingTimeInterval(12 * 3600)
        #expect(person.nextBirthday(from: noon, calendar: utcCalendar) == date(2026, 10, 22))
    }

    @Test func leapDayBirthdayFallsOnFirstOfMarch() {
        let person = Person(name: "Anna", birthday: date(2000, 2, 29))
        #expect(person.nextBirthday(from: date(2026, 10, 22), calendar: utcCalendar) == date(2027, 3, 1))
        #expect(person.nextBirthday(from: date(2027, 10, 22), calendar: utcCalendar) == date(2028, 2, 29))
    }

    @Test func noBirthdayMeansNoNextBirthday() {
        #expect(Person(name: "Anna").nextBirthday() == nil)
    }

    @Test func formattedAddressSkipsEmptyParts() {
        let person = Person(name: "Anna")
        person.street = "Lindenstraße 5"
        person.city = "Berlin"
        #expect(person.formattedAddress == "Lindenstraße 5\nBerlin")
    }
}
