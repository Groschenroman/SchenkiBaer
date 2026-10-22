import Contacts
import Foundation

/// The values in the person form. Changes only reach the `Person` on save, so "Abbrechen" discards them.
struct PersonDraft: Equatable {
    var name = ""
    var photoData: Data?
    var hasBirthday = false
    var birthday = Date.now
    var street = ""
    var postalCode = ""
    var city = ""
    var country = ""
    var notes = ""
    var contactIdentifier: String?

    init() {}

    init(person: Person) {
        name = person.name
        photoData = person.photoData
        hasBirthday = person.birthday != nil
        birthday = person.birthday ?? .now
        street = person.street
        postalCode = person.postalCode
        city = person.city
        country = person.country
        notes = person.notes
        contactIdentifier = person.contactIdentifier
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool {
        !trimmedName.isEmpty
    }

    func apply(to person: Person) {
        func trimmed(_ text: String) -> String {
            text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        person.name = trimmedName
        person.photoData = photoData
        person.birthday = hasBirthday ? birthday : nil
        person.street = trimmed(street)
        person.postalCode = trimmed(postalCode)
        person.city = trimmed(city)
        person.country = trimmed(country)
        person.notes = trimmed(notes)
        person.contactIdentifier = contactIdentifier
    }

    /// Copies name, birthday, the first postal address and the photo from a contact.
    /// Fields the contact doesn't have keep their current value. The photo is not downscaled here.
    mutating func importContact(_ contact: CNContact, calendar: Calendar = .current) {
        contactIdentifier = contact.identifier

        if contact.areKeysAvailable([CNContactFormatter.descriptorForRequiredKeys(for: .fullName)]),
           let fullName = CNContactFormatter.string(from: contact, style: .fullName), !fullName.isEmpty {
            name = fullName
        } else if contact.isKeyAvailable(CNContactOrganizationNameKey), !contact.organizationName.isEmpty {
            name = contact.organizationName
        }

        if contact.isKeyAvailable(CNContactBirthdayKey),
           let components = contact.birthday, let month = components.month, let day = components.day,
           let date = calendar.date(from: DateComponents(
               year: components.year ?? Person.unknownBirthYear, month: month, day: day
           )) {
            hasBirthday = true
            birthday = date
        }

        if contact.isKeyAvailable(CNContactPostalAddressesKey),
           let address = contact.postalAddresses.first?.value {
            street = address.street
            postalCode = address.postalCode
            city = address.city
            country = address.country
        }

        if contact.isKeyAvailable(CNContactImageDataKey), let imageData = contact.imageData {
            photoData = imageData
        } else if contact.isKeyAvailable(CNContactThumbnailImageDataKey), let thumbnail = contact.thumbnailImageData {
            photoData = thumbnail
        }
    }
}
