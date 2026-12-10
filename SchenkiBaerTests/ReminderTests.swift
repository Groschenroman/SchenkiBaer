import Foundation
import SwiftData
import Testing
@testable import SchenkiBaer

@MainActor
struct ReminderTests {
    let context: ModelContext
    let now = date(2026, 12, 1)

    init() throws {
        context = try makeContext()
    }

    func gift(_ title: String, occasion: Occasion?, for people: [Person] = [], status: GiftStatus = .idea) -> Gift {
        let gift = Gift(title: title, status: status, recipients: people)
        context.insert(gift)
        gift.occasion = occasion
        return gift
    }

    @Test func everyBirthdayIsAnEventWithItsIdeas() {
        let anna = Person(name: "Anna", birthday: date(1990, 12, 20))
        let ben = Person(name: "Ben", birthday: date(1985, 2, 3))
        context.insert(anna)
        context.insert(ben)
        _ = gift("Buch", occasion: .birthday, for: [anna])
        _ = gift("Alter Schal", occasion: .birthday, for: [anna], status: .given)

        let events = ReminderPlanner.events(people: [anna, ben], gifts: [], now: now, calendar: utcCalendar)
        #expect(events.map(\.title) == ["Geburtstag von Anna", "Geburtstag von Ben"])
        #expect(events.map(\.date) == [date(2026, 12, 20), date(2027, 2, 3)])

        let withGifts = ReminderPlanner.events(
            people: [anna], gifts: (try? context.fetch(FetchDescriptor<Gift>())) ?? [], now: now, calendar: utcCalendar
        )
        #expect(withGifts.first?.details == "Geschenkideen: Buch")
    }

    @Test func openGiftsForOneHolidayMakeOneEventAndGivenOnesNone() {
        let gifts = [
            gift("Schal", occasion: .christmas),
            gift("Buch", occasion: .christmas),
            gift("Kerze", occasion: .christmas, status: .given),
            gift("Vase", occasion: .wedding),
        ]
        let events = ReminderPlanner.events(people: [], gifts: gifts, now: now, calendar: utcCalendar)
        #expect(events.count == 1)
        #expect(events.first?.title == "Weihnachten")
        #expect(events.first?.date == date(2026, 12, 24))
        #expect(events.first?.details == "Noch offen: Schal und Buch")
    }

    @Test func aWeddingGiftWithADateIsAnEvent() {
        let vase = gift("Vase", occasion: .wedding)
        vase.giftDate = date(2027, 5, 1)
        let events = ReminderPlanner.events(people: [], gifts: [vase], now: now, calendar: utcCalendar)
        #expect(events.map(\.occasion) == [.builtIn(.wedding)])
    }

    @Test func remindersComeAtTenTheChosenDaysBeforeAndSkipMutedOrPastOnes() {
        let christmas = ReminderEvent(id: "x", date: date(2026, 12, 24), occasion: .builtIn(.christmas), title: "Weihnachten", details: "Noch offen: Schal")
        let soon = ReminderEvent(id: "y", date: date(2026, 12, 3), occasion: .builtIn(.birthday), title: "Geburtstag von Anna", details: "Noch keine Geschenkidee.")

        let reminders = ReminderPlanner.reminders(for: [christmas, soon], leadDays: 7, muted: [], now: now, calendar: utcCalendar)
        // Anna's birthday is in two days: a week before has passed.
        #expect(reminders.map(\.id) == ["x"])
        #expect(reminders.first?.fireDate == DateComponents(year: 2026, month: 12, day: 17, hour: 10, minute: 0))
        #expect(reminders.first?.body == "In 7 Tagen · Noch offen: Schal")

        #expect(ReminderPlanner.reminders(for: [christmas], leadDays: 7, muted: ["christmas"], now: now, calendar: utcCalendar).isEmpty)
        #expect(ReminderPlanner.reminders(for: [soon], leadDays: 0, muted: [], now: now, calendar: utcCalendar).first?.body
            == "Heute · Noch keine Geschenkidee.")
    }

    @Test func remindersComeAtTheChosenTime() {
        let christmas = ReminderEvent(id: "x", date: date(2026, 12, 24), occasion: .builtIn(.christmas), title: "Weihnachten", details: "Noch offen: Schal")
        let reminders = ReminderPlanner.reminders(for: [christmas], leadDays: 1, muted: [], time: 18 * 60 + 30, now: now, calendar: utcCalendar)
        #expect(reminders.first?.fireDate == DateComponents(year: 2026, month: 12, day: 23, hour: 18, minute: 30))
    }

    @Test func atMostTheLimitAndTheSoonestFirst() {
        let events = (1...80).map { day in
            ReminderEvent(id: "\(day)", date: utcCalendar.date(byAdding: .day, value: day + 10, to: now)!, occasion: .none, title: "T", details: "D")
        }
        let reminders = ReminderPlanner.reminders(for: events.reversed(), leadDays: 1, muted: [], now: now, calendar: utcCalendar)
        #expect(reminders.count == 60)
        #expect(reminders.first?.id == "1")
    }
}
