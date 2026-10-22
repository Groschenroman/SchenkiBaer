import Foundation
import SwiftData

/// Sample data for SwiftUI previews, kept in memory only.
enum PreviewData {
    static let container: ModelContainer = {
        let container = try! ModelContainer(
            for: Schema(AppSchema.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        insertSamples(into: container.mainContext)
        return container
    }()

    /// The sample gifts, newest first.
    static var gifts: [Gift] {
        let descriptor = FetchDescriptor<Gift>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return try! container.mainContext.fetch(descriptor)
    }

    /// The sample people, sorted by name.
    static var people: [Person] {
        try! container.mainContext.fetch(FetchDescriptor<Person>(sortBy: [SortDescriptor(\.name)]))
    }

    static func insertSamples(into context: ModelContext) {
        let calendar = Calendar.current
        func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day))!
        }

        let anna = Person(name: "Anna Schmidt", birthday: date(1990, 3, 14))
        anna.street = "Lindenstraße 5"
        anna.postalCode = "10969"
        anna.city = "Berlin"
        let ben = Person(name: "Ben Wagner", birthday: date(1985, 11, 2))
        let clara = Person(name: "Clara Becker")
        [anna, ben, clara].forEach(context.insert)

        let book = Gift(title: "Kochbuch „Levante“", recipient: anna)
        book.price = 34
        book.occasion = .birthday
        book.urlString = "www.example.com/kochbuch"

        let scarf = Gift(title: "Wollschal", status: .given, recipient: anna)
        scarf.price = 49.9
        scarf.occasion = .christmas
        scarf.giftDate = date(2025, 12, 24)

        let concert = Gift(title: "Konzertkarten", status: .ordered, recipient: ben)
        concert.price = 120
        concert.occasion = .birthday
        concert.contributors = [clara]

        let plant = Gift(title: "Monstera", status: .given, recipient: ben)
        plant.giftDate = date(2024, 11, 2)
        plant.occasion = .birthday

        [book, scarf, concert, plant].forEach(context.insert)
    }
}
