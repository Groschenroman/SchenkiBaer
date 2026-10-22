import Contacts
import Foundation
import Testing
@testable import DenkGeschenk

@MainActor
struct PersonDraftTests {
    func contact(birthday: DateComponents? = nil) -> CNMutableContact {
        let contact = CNMutableContact()
        contact.givenName = "Anna"
        contact.familyName = "Schmidt"
        contact.birthday = birthday
        let address = CNMutablePostalAddress()
        address.street = "Lindenstraße 5"
        address.postalCode = "10969"
        address.city = "Berlin"
        address.country = "Deutschland"
        contact.postalAddresses = [CNLabeledValue(label: CNLabelHome, value: address)]
        return contact
    }

    @Test func importsNameBirthdayAndAddress() {
        var draft = PersonDraft()
        let contact = contact(birthday: DateComponents(year: 1990, month: 3, day: 14))
        draft.importContact(contact, calendar: utcCalendar)

        #expect(draft.name == "Anna Schmidt")
        #expect(draft.hasBirthday)
        #expect(draft.birthday == date(1990, 3, 14))
        #expect(draft.street == "Lindenstraße 5")
        #expect(draft.postalCode == "10969")
        #expect(draft.city == "Berlin")
        #expect(draft.country == "Deutschland")
        #expect(draft.contactIdentifier == contact.identifier)
    }

    @Test func birthdayWithoutYearUsesPlaceholderYear() {
        var draft = PersonDraft()
        draft.importContact(contact(birthday: DateComponents(month: 2, day: 29)), calendar: utcCalendar)
        #expect(draft.birthday == date(Person.unknownBirthYear, 2, 29))
    }

    @Test func importKeepsFieldsTheContactLacks() {
        var draft = PersonDraft()
        draft.notes = "Mag Tee"
        draft.hasBirthday = true
        draft.birthday = date(1990, 3, 14)
        draft.importContact(CNMutableContact(), calendar: utcCalendar)

        #expect(draft.name.isEmpty)
        #expect(draft.notes == "Mag Tee")
        #expect(draft.birthday == date(1990, 3, 14))
    }

    @Test func companyNameIsUsedWhenThereIsNoPersonName() {
        let company = CNMutableContact()
        company.organizationName = "Blumen Becker"
        var draft = PersonDraft()
        draft.importContact(company)
        #expect(draft.name == "Blumen Becker")
    }

    @Test func applyTrimsAndClearsBirthday() {
        var draft = PersonDraft()
        draft.name = "  Ben  "
        draft.city = " Köln "
        draft.hasBirthday = false
        let person = Person(name: "", birthday: date(1985, 11, 2))
        draft.apply(to: person)

        #expect(person.name == "Ben")
        #expect(person.city == "Köln")
        #expect(person.birthday == nil)
    }

    @Test func cannotSaveWithoutName() {
        var draft = PersonDraft()
        draft.name = "  "
        #expect(!draft.canSave)
        draft.name = "Ben"
        #expect(draft.canSave)
    }

    @Test func draftRoundTripsThroughPerson() {
        let person = Person(name: "Anna Schmidt", birthday: date(1990, 3, 14))
        person.street = "Lindenstraße 5"
        person.postalCode = "10969"
        person.city = "Berlin"
        person.notes = "Mag Tee"
        person.contactIdentifier = "abc"

        let draft = PersonDraft(person: person)
        let copy = Person(name: "")
        draft.apply(to: copy)
        #expect(PersonDraft(person: copy) == draft)
    }
}
