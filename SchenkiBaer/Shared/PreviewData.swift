import Foundation
import ImageIO
import SwiftData

/// Sample data for SwiftUI previews, kept in memory only.
enum PreviewData {
    static let container: ModelContainer = {
        let container = try! ModelContainer(
            for: Schema(AppSchema.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        insertSamples(into: container.mainContext)
        AvatarHues.assignMissing(in: container.mainContext)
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
        // Clara's birthday is always a few days ahead, so the birthday bear shows in the samples.
        let inThreeDays = calendar.date(byAdding: .day, value: 3, to: .now)!
        let clara = Person(name: "Clara Becker", birthday: calendar.date(byAdding: .year, value: -30, to: inThreeDays))
        [anna, ben, clara].forEach(context.insert)

        let book = Gift(title: "Kochbuch „Levante“", recipients: [anna])
        book.price = 34
        book.occasion = .birthday
        book.urlString = "www.example.com/kochbuch"

        let scarf = Gift(title: "Wollschal", status: .given, recipients: [anna])
        scarf.price = 49.9
        scarf.occasion = .christmas
        scarf.giftDate = date(2025, 12, 24)

        let concert = Gift(title: "Konzertkarten", status: .ordered, recipients: [ben])
        concert.price = 120
        concert.occasion = .birthday
        concert.contributors = [clara]

        let plant = Gift(title: "Monstera", status: .given, recipients: [ben])
        plant.giftDate = date(2024, 11, 2)
        plant.occasion = .birthday
        plant.photoData = samplePhoto()

        [book, scarf, concert, plant].forEach(context.insert)
    }

    /// A drawn stand-in for a photo, so the samples show what a gift with a photo looks like: a green gradient
    /// with a light leaf shape. CoreGraphics only: the samples are made before the app has launched, and UIKit
    /// drawing that early stops the app's accent color from loading.
    private static func samplePhoto() -> Data? {
        let width = 600, height = 400
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else { return nil }
        let colors = [CGColor(srgbRed: 0.20, green: 0.78, blue: 0.40, alpha: 1), CGColor(srgbRed: 0.10, green: 0.55, blue: 0.45, alpha: 1)]
        let gradient = CGGradient(colorsSpace: nil, colors: colors as CFArray, locations: nil)!
        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: height), end: .zero, options: [])
        let leaf = CGMutablePath()
        leaf.move(to: CGPoint(x: 200, y: 110))
        leaf.addQuadCurve(to: CGPoint(x: 400, y: 290), control: CGPoint(x: 210, y: 300))
        leaf.addQuadCurve(to: CGPoint(x: 200, y: 110), control: CGPoint(x: 390, y: 100))
        context.addPath(leaf)
        context.setFillColor(CGColor(gray: 1, alpha: 0.85))
        context.fillPath()
        guard let image = context.makeImage() else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, "public.jpeg" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, nil)
        return CGImageDestinationFinalize(destination) ? data as Data : nil
    }
}
