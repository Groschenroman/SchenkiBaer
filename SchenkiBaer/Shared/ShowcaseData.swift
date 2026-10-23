#if DEBUG
import SwiftData
import UIKit

/// Richer sample data for the App Store screenshots: launch with "-uiTesting -showcase". Names and titles follow
/// the app's language (German or English). The gifts' stand-in photos are drawn after launch, with
/// `addPhotos(in:)`: drawing with UIKit before the app has launched stops its accent color from loading.
enum ShowcaseData {
    static var isRequested: Bool { CommandLine.arguments.contains("-showcase") }

    private static var german: Bool { Locale.preferredLanguages.first?.hasPrefix("de") ?? true }

    private static func text(_ de: String, _ en: String) -> String { german ? de : en }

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
        [anna, ben, clara, grandma, leo].forEach(context.insert)

        var order = 0.0
        func gift(_ de: String, _ en: String, status: GiftStatus, for person: Person, _ occasion: Occasion,
                  price: Decimal? = nil, given: Date? = nil) -> Gift {
            let gift = Gift(title: text(de, en), status: status, recipient: person)
            gift.occasion = occasion
            gift.price = price
            gift.giftDate = given
            // Newest first in the list: the first gift made here is the newest.
            order += 1
            gift.createdAt = Date.now.addingTimeInterval(-order * 3600)
            context.insert(gift)
            return gift
        }

        let tickets = gift("Konzertkarten", "Concert tickets", status: .ordered, for: anna, .birthday, price: 120)
        tickets.contributors = [ben, clara]
        tickets.urlString = "www.example.com/tickets"
        tickets.notes = text("Zwei Plätze im Parkett, zusammen mit Ben und Clara.", "Two stalls seats, together with Ben and Clara.")
        _ = gift("Teekanne aus Ton", "Clay teapot", status: .ready, for: clara, .birthday, price: 45)
        _ = gift("Selbstgestrickter Schal", "Hand-knitted scarf", status: .inProgress, for: grandma, .christmas)
        _ = gift("Kochbuch „Levante“", "Cookbook \"Levante\"", status: .idea, for: anna, .christmas, price: 34)
        _ = gift("Sternenprojektor", "Star projector", status: .idea, for: leo, .birthday, price: 39.9)
        _ = gift("Kamera-Gurt", "Camera strap", status: .given, for: anna, .birthday, price: 29, given: date(2025, 3, 14))
        _ = gift("Monstera", "Monstera", status: .given, for: ben, .birthday, given: date(2025, 11, 30))
        _ = gift("Puzzle, 1000 Teile", "1000-piece puzzle", status: .given, for: grandma, .christmas, price: 19, given: date(2025, 12, 24))
        _ = gift("Konzert-Poster", "Concert poster", status: .given, for: anna, .christmas, price: 24, given: date(2024, 12, 24))
    }

    /// Draws a stand-in photo for each gift that has none: a soft gradient with a fitting symbol.
    static func addPhotos(in context: ModelContext) {
        let looks: [String: (String, UIColor, UIColor)] = [
            text("Konzertkarten", "Concert tickets"): ("ticket.fill", .systemPurple, .systemIndigo),
            text("Teekanne aus Ton", "Clay teapot"): ("cup.and.saucer.fill", .systemTeal, .systemGreen),
            text("Kochbuch „Levante“", "Cookbook \"Levante\""): ("book.closed.fill", .systemOrange, .systemRed),
            text("Sternenprojektor", "Star projector"): ("moon.stars.fill", .systemIndigo, .black),
            text("Kamera-Gurt", "Camera strap"): ("camera.fill", .systemGray, .darkGray),
            "Monstera": ("leaf.fill", .systemGreen, .systemTeal),
            text("Puzzle, 1000 Teile", "1000-piece puzzle"): ("puzzlepiece.fill", .systemYellow, .systemOrange),
            text("Konzert-Poster", "Concert poster"): ("music.note", .systemPink, .systemPurple),
        ]
        guard let gifts = try? context.fetch(FetchDescriptor<Gift>()) else { return }
        for gift in gifts where gift.photoData == nil {
            guard let (symbol, top, bottom) = looks[gift.title] else { continue }
            gift.photoData = photo(symbol: symbol, top: top, bottom: bottom)
        }
    }

    private static func photo(symbol: String, top: UIColor, bottom: UIColor) -> Data? {
        let size = CGSize(width: 600, height: 600)
        let image = UIGraphicsImageRenderer(size: size).image { context in
            let colors = [top.cgColor, bottom.cgColor] as CFArray
            let gradient = CGGradient(colorsSpace: nil, colors: colors, locations: nil)!
            context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            let configuration = UIImage.SymbolConfiguration(pointSize: 230, weight: .semibold)
            let icon = UIImage(systemName: symbol, withConfiguration: configuration)!.withTintColor(.white.withAlphaComponent(0.88))
            icon.draw(at: CGPoint(x: (size.width - icon.size.width) / 2, y: (size.height - icon.size.height) / 2))
        }
        return image.jpegData(compressionQuality: 0.85)
    }
}
#endif
