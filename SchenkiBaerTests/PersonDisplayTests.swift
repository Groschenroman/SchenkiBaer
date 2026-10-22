import Foundation
import Testing
@testable import SchenkiBaer

@MainActor
struct PersonDisplayTests {
    @Test func daysUntilNextBirthday() {
        let person = Person(name: "Anna", birthday: date(1990, 3, 14))
        #expect(person.daysUntilNextBirthday(from: date(2026, 3, 14), calendar: utcCalendar) == 0)
        #expect(person.daysUntilNextBirthday(from: date(2026, 3, 13), calendar: utcCalendar) == 1)
        #expect(person.daysUntilNextBirthday(from: date(2026, 3, 15), calendar: utcCalendar) == 364)
    }

    @Test func birthdaySoonMeansWithinAWeek() {
        let person = Person(name: "Anna", birthday: date(1990, 3, 14))
        #expect(person.hasBirthdaySoon(from: date(2026, 3, 14), calendar: utcCalendar))
        #expect(person.hasBirthdaySoon(from: date(2026, 3, 7), calendar: utcCalendar))
        #expect(!person.hasBirthdaySoon(from: date(2026, 3, 6), calendar: utcCalendar))
        #expect(!Person(name: "Ben").hasBirthdaySoon())
    }

    @Test func ageAtNextBirthday() {
        let person = Person(name: "Anna", birthday: date(1990, 3, 14))
        #expect(person.ageAtNextBirthday(from: date(2026, 3, 1), calendar: utcCalendar) == 36)
        #expect(person.ageAtNextBirthday(from: date(2026, 3, 14), calendar: utcCalendar) == 36)
        #expect(person.ageAtNextBirthday(from: date(2026, 3, 15), calendar: utcCalendar) == 37)
    }

    @Test func unknownBirthYearHasNoAge() {
        let person = Person(name: "Anna", birthday: date(Person.unknownBirthYear, 3, 14))
        #expect(!person.birthdayHasYear(calendar: utcCalendar))
        #expect(person.ageAtNextBirthday(from: date(2026, 3, 1), calendar: utcCalendar) == nil)
        #expect(person.daysUntilNextBirthday(from: date(2026, 3, 1), calendar: utcCalendar) == 13)
    }

    @Test(arguments: [
        ("Anna Schmidt", "AS"),
        ("ben", "B"),
        ("Clara Maria Becker", "CM"),
        ("", ""),
    ])
    func initials(name: String, expected: String) {
        #expect(Person(name: name).initials == expected)
    }

    @Test func searchMatchesNameCityAndNotes() {
        let person = Person(name: "Anna Schmidt")
        person.city = "München"
        person.notes = "Mag Tee"
        #expect(person.matches(searchText: ""))
        #expect(person.matches(searchText: "schmidt"))
        #expect(person.matches(searchText: "munchen"))
        #expect(person.matches(searchText: "tee"))
        #expect(!person.matches(searchText: "Ben"))
    }

    @Test func sortsByNameOrNextBirthday() {
        let anna = Person(name: "Anna", birthday: date(1990, 12, 1))
        let ben = Person(name: "Ben", birthday: date(1985, 4, 1))
        let clara = Person(name: "Clara")
        let people = [clara, anna, ben]
        let today = date(2026, 3, 1)

        #expect(Person.sorted(people, by: .name).map(\.name) == ["Anna", "Ben", "Clara"])
        #expect(
            Person.sorted(people, by: .nextBirthday, from: today, calendar: utcCalendar).map(\.name)
                == ["Ben", "Anna", "Clara"]
        )
    }
}
