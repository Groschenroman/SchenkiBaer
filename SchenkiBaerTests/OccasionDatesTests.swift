import Foundation
import Testing
@testable import SchenkiBaer

@MainActor
struct OccasionDatesTests {
    func next(_ occasion: Occasion, from start: Date) -> Date? {
        occasion.nextDate(onOrAfter: start, calendar: utcCalendar)
    }

    @Test func christmasIsChristmasEveAndRollsOverAfterIt() {
        #expect(next(.christmas, from: date(2026, 12, 10)) == date(2026, 12, 24))
        #expect(next(.christmas, from: date(2026, 12, 24)) == date(2026, 12, 24))
        #expect(next(.christmas, from: date(2026, 12, 25)) == date(2027, 12, 24))
    }

    @Test func easterIsWesternEasterSunday() {
        #expect(Occasion.easterSunday(in: 2026, calendar: utcCalendar) == date(2026, 4, 5))
        #expect(Occasion.easterSunday(in: 2027, calendar: utcCalendar) == date(2027, 3, 28))
        #expect(Occasion.easterSunday(in: 2038, calendar: utcCalendar) == date(2038, 4, 25))
        #expect(next(.easter, from: date(2026, 4, 6)) == date(2027, 3, 28))
    }

    @Test func jewishHolidaysFollowTheHebrewCalendar() {
        #expect(next(.hanukkah, from: date(2026, 1, 1)) == date(2026, 12, 5))
        #expect(next(.purim, from: date(2026, 1, 1)) == date(2026, 3, 3))
        // 5787 is a leap year: Purim falls in Adar II.
        #expect(next(.purim, from: date(2026, 3, 4)) == date(2027, 3, 23))
    }

    @Test func eidsFollowUmmAlQuraAndMayBeOffByADay() {
        #expect(next(.eidAlFitr, from: date(2026, 1, 1)) == date(2026, 3, 20))
        #expect(next(.eidAlAdha, from: date(2026, 1, 1)) == date(2026, 5, 27))
        #expect(Occasion.eidAlFitr.hasApproximateDate)
        #expect(!Occasion.christmas.hasApproximateDate)
    }

    @Test func newrozIsTheTwentyFirstOfMarch() {
        #expect(next(.newroz, from: date(2026, 3, 22)) == date(2027, 3, 21))
    }

    @Test func personalOccasionsHaveNoDayOfTheirOwn() {
        for occasion in Occasion.allCases where occasion.category != .holiday {
            #expect(next(occasion, from: date(2026, 1, 1)) == nil)
        }
        for occasion in Occasion.allCases where occasion.category == .holiday {
            #expect(next(occasion, from: date(2026, 1, 1)) != nil)
        }
    }

    @Test func aGiftsOwnDateWins() throws {
        let context = try makeContext()
        let gift = Gift(title: "Schal")
        context.insert(gift)
        gift.occasion = .christmas
        gift.giftDate = date(2026, 12, 20)
        #expect(gift.due(from: date(2026, 12, 1), calendar: utcCalendar) == GiftDue(date: date(2026, 12, 20), source: .own))
    }

    @Test func aHolidayGiftWithoutADateGetsTheHolidaysNextDay() throws {
        let context = try makeContext()
        let gift = Gift(title: "Schal")
        context.insert(gift)
        gift.occasion = .christmas
        #expect(gift.due(from: date(2026, 12, 25), calendar: utcCalendar) == GiftDue(date: date(2027, 12, 24), source: .holiday(.christmas)))
    }

    @Test func aBirthdayGiftGetsTheNearestBirthdayOfItsRecipients() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna", birthday: date(1990, 6, 1))
        let ben = Person(name: "Ben", birthday: date(1988, 2, 1))
        let gift = Gift(title: "Ausflug", recipients: [anna, ben])
        [anna, ben].forEach(context.insert)
        context.insert(gift)
        gift.occasion = .birthday
        #expect(gift.due(from: date(2026, 3, 1), calendar: utcCalendar) == GiftDue(date: date(2026, 6, 1), source: .birthday))
    }

    @Test func givenGiftsAndOtherOccasionsGetNoAutomaticDate() throws {
        let context = try makeContext()
        let gift = Gift(title: "Vase")
        context.insert(gift)
        gift.occasion = .wedding
        #expect(gift.due(from: date(2026, 1, 1), calendar: utcCalendar) == nil)
        gift.occasion = .christmas
        gift.statusRaw = GiftStatus.given.rawValue
        #expect(gift.due(from: date(2026, 1, 1), calendar: utcCalendar) == nil)
    }
}
