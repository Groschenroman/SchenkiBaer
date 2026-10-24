#if DEBUG
import Foundation
import SwiftData

/// Richer sample data for the App Store screenshots: launch with "-uiTesting -showcase". Names and titles follow
/// the app's language (German or English). Some gifts get real photos, read from the folder given with
/// "-showcasePhotos <folder>" (Design/AppStore/Photos, kept out of the repository); the others show their status
/// icon, so the list mixes both.
enum ShowcaseData {
    static var isRequested: Bool { CommandLine.arguments.contains("-showcase") }

    private static var german: Bool { Locale.preferredLanguages.first?.hasPrefix("de") ?? true }

    private static func text(_ de: String, _ en: String) -> String { german ? de : en }

    private static func photo(_ name: String) -> Data? {
        guard let folder = UserDefaults.standard.string(forKey: "showcasePhotos") else { return nil }
        return try? Data(contentsOf: URL(filePath: folder).appending(path: name))
    }

    static func insert(into context: ModelContext) {
        let calendar = Calendar.current
        func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day))!
        }

        let anna = Person(name: text("Anna Schmidt", "Emma Walker"), birthday: date(1990, 3, 14))
        anna.city = text("Berlin", "Seattle")
        anna.notes = text("Liebt Kochen und Konzerte, Schalfarbe: Senfgelb", "Loves cooking and concerts, favourite colour: mustard")
        let ben = Person(name: text("Ben Wagner", "Ben Carter"), birthday: date(1985, 11, 30))
        // Clara's birthday is always a few days ahead, so the birthday bear shows.
        let inThreeDays = calendar.date(byAdding: .day, value: 3, to: .now)!
        let clara = Person(name: text("Clara Becker", "Clara Hughes"), birthday: calendar.date(byAdding: .year, value: -30, to: inThreeDays))
        let grandma = Person(name: text("Oma Ilse", "Grandma Rose"), birthday: date(1948, 6, 21))
        let leo = Person(name: text("Leo Hartmann", "Leo Bennett"), birthday: date(2015, 8, 9))
        let hatice = Person(name: "Hatice Aslan", birthday: date(1993, 5, 2))
        let orkan = Person(name: "Orkan Altug", birthday: date(1988, 9, 17))
        let abdoulaye = Person(name: "Abdoulaye Mirembe", birthday: date(1979, 1, 25))
        let anjuma = Person(name: "Anjuma Amini", birthday: date(1996, 7, 4))
        [anna, ben, clara, grandma, leo, hatice, orkan, abdoulaye, anjuma].forEach(context.insert)

        var order = 0.0
        func gift(_ de: String, _ en: String, status: GiftStatus, for person: Person, _ occasion: Occasion,
                  price: Decimal? = nil, given: Date? = nil, photo name: String? = nil) -> Gift {
            let gift = Gift(title: text(de, en), status: status, recipients: [person])
            gift.occasion = occasion
            gift.price = price
            gift.giftDate = given
            gift.photoData = name.flatMap(photo)
            // Newest first in the list: the first gift made here is the newest.
            order += 1
            gift.createdAt = Date.now.addingTimeInterval(-order * 3600)
            context.insert(gift)
            return gift
        }

        let escapeRoom = gift("Escape Room „Babylon Berlin“", "Escape room \u{201C}Babylon Berlin\u{201D}", status: .ordered,
                              for: abdoulaye, .wedding, price: 75, photo: "escape-room.jpg")
        // A gift for a couple, given together with friends, for the screenshot of several people on one gift.
        escapeRoom.recipients = [abdoulaye, anjuma]
        escapeRoom.contributors = [hatice, orkan]
        _ = gift("Teekanne aus Ton", "Clay teapot", status: .ready, for: clara, .birthday, price: 45)
        let book = gift("Buch: „Beautiful Trouble“", "Book: \u{201C}Beautiful Trouble\u{201D}", status: .ready,
                        for: orkan, .eidAlAdha, price: 25, photo: "pocket-book.jpg")
        book.contributors = [hatice]
        book.urlString = "www.example.com/beautiful-trouble"
        book.notes = text("Taschenbuchausgabe, zusammen mit Hatice.", "Paperback edition, together with Hatice.")
        _ = gift("Selbstgestrickter Schal", "Hand-knitted scarf", status: .inProgress, for: grandma, .christmas)
        _ = gift("Spielkarten Doppelpack", "Playing cards, double pack", status: .idea, for: hatice, .thanks,
                 price: 9.99, photo: "playing-cards.jpg")
        let tickets = gift("Konzertkarten", "Concert tickets", status: .ordered, for: anna, .birthday, price: 120,
                           photo: "concert-tickets.jpg")
        tickets.contributors = [ben, clara]
        _ = gift("Kochbuch „Levante“", "Cookbook \u{201C}Levante\u{201D}", status: .idea, for: anna, .hanukkah, price: 34)
        _ = gift("Sternenprojektor", "Star projector", status: .idea, for: leo, .birthday, price: 39.9)
        _ = gift("Kamera-Gurt", "Camera strap", status: .given, for: anna, .birthday, price: 29, given: date(2025, 3, 14))
        _ = gift("Monstera", "Monstera", status: .given, for: ben, .birthday, given: date(2025, 11, 30), photo: "monstera-plant.jpg")
        _ = gift("Puzzle, 1000 Teile", "1000-piece puzzle", status: .given, for: grandma, .christmas, price: 19, given: date(2025, 12, 24))
        _ = gift("Konzert-Poster", "Concert poster", status: .given, for: anna, .hanukkah, price: 24, given: date(2024, 12, 14))
    }
}
#endif
