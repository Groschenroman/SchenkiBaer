import Foundation
import SwiftData

@Model
final class Person {
    // Every property has a default or is optional so the model stays CloudKit-compatible.
    var name: String = ""
    var birthday: Date?
    var street: String = ""
    var postalCode: String = ""
    var city: String = ""
    var country: String = ""
    var notes: String = ""
    /// Set when the person was imported from the phone's contacts.
    var contactIdentifier: String?
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date = Date.now
    /// The hue of the person's avatar without a photo, from 0 to 1. Picked when the person is added and kept
    /// (see `AvatarHues`).
    var avatarHue: Double?

    /// Gifts this person receives, alone or with others. Inverse of `Gift.recipients`.
    var giftsReceived: [Gift]? = []
    /// Gifts this person gives together with others. Inverse of `Gift.contributors`.
    var contributedGifts: [Gift]? = []
    /// Inverse of the old `Gift.legacyRecipient`. Don't use it.
    @Relationship(originalName: "receivedGifts") var legacyReceivedGifts: [Gift]? = []

    init(name: String, birthday: Date? = nil) {
        self.name = name
        self.birthday = birthday
    }

    /// Gifts already given to this person, grouped by year, newest year first.
    var givenGiftsByYear: [(year: Int, gifts: [Gift])] {
        let calendar = Calendar.current
        let given = (giftsReceived ?? []).filter { $0.status == .given }
        let grouped = Dictionary(grouping: given) { calendar.component(.year, from: $0.giftDate ?? $0.createdAt) }
        return grouped
            .map { year, gifts in
                (year, gifts.sorted { ($0.giftDate ?? $0.createdAt) > ($1.giftDate ?? $1.createdAt) })
            }
            .sorted { $0.year > $1.year }
    }

    /// Gifts for this person that haven't been given yet, newest first.
    var openGifts: [Gift] {
        (giftsReceived ?? [])
            .filter { $0.status != .given }
            .sorted { $0.createdAt > $1.createdAt }
    }

    /// The next birthday on or after `date`. A 29 February birthday falls on 1 March in other years.
    func nextBirthday(from date: Date = .now, calendar: Calendar = .current) -> Date? {
        guard let birthday else { return nil }
        let components = calendar.dateComponents([.month, .day], from: birthday)
        let startOfDay = calendar.startOfDay(for: date)
        return calendar.nextDate(
            after: startOfDay.addingTimeInterval(-1),
            matching: components,
            matchingPolicy: .nextTime
        )
    }

    /// Stored as the year of a birthday whose year is unknown, as Apple's Contacts app does. 1604 is a leap year, so 29 February still works.
    static let unknownBirthYear = 1604

    func birthdayHasYear(calendar: Calendar = .current) -> Bool {
        guard let birthday else { return false }
        return calendar.component(.year, from: birthday) != Self.unknownBirthYear
    }

    /// Days from `date` until the next birthday. 0 means today.
    func daysUntilNextBirthday(from date: Date = .now, calendar: Calendar = .current) -> Int? {
        guard let next = nextBirthday(from: date, calendar: calendar) else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: next).day
    }

    /// The age the person turns on their next birthday, or `nil` if the birth year is unknown.
    func ageAtNextBirthday(from date: Date = .now, calendar: Calendar = .current) -> Int? {
        guard let birthday, birthdayHasYear(calendar: calendar),
              let next = nextBirthday(from: date, calendar: calendar)
        else { return nil }
        return calendar.component(.year, from: next) - calendar.component(.year, from: birthday)
    }

    var formattedAddress: String {
        [street, [postalCode, city].filter { !$0.isEmpty }.joined(separator: " "), country]
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }
}
