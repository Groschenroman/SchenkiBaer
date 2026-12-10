import Foundation

/// The values in the gift form. Changes only reach the `Gift` on save, so "Abbrechen" discards them.
struct GiftDraft: Equatable {
    var title = ""
    var notes = ""
    var photoData: Data?
    var urlString = ""
    var priceText = ""
    /// 1 to `quantities.upperBound`; stored as `nil` when it's 1.
    var quantity = 1
    var status: GiftStatus = .idea
    var occasion: OccasionChoice?
    var occasionNote = ""
    var hasGiftDate = false
    var giftDate = Date.now
    var recipients: Set<Person> = []
    var contributors: Set<Person> = []

    init(recipient: Person? = nil) {
        recipients = Set([recipient].compactMap(\.self))
    }

    init(gift: Gift, locale: Locale = .current) {
        title = gift.title
        notes = gift.notes
        photoData = gift.photoData
        urlString = gift.urlString ?? ""
        priceText = gift.price.map { Self.priceText(for: $0, locale: locale) } ?? ""
        quantity = gift.quantity ?? 1
        status = gift.status
        occasion = gift.occasionChoice
        occasionNote = gift.occasionNote ?? ""
        hasGiftDate = gift.giftDate != nil
        giftDate = gift.giftDate ?? .now
        recipients = Set(gift.recipients ?? [])
        contributors = Set(gift.contributors ?? [])
    }

    /// The choices in the form's quantity menu.
    static let quantities = 1...20

    var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isPriceValid: Bool {
        priceText.trimmingCharacters(in: .whitespaces).isEmpty || Self.parsePrice(priceText) != nil
    }

    var canSave: Bool {
        !trimmedTitle.isEmpty && isPriceValid
    }

    func apply(to gift: Gift, locale: Locale = .current) {
        gift.title = trimmedTitle
        gift.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        gift.photoData = photoData
        let url = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        gift.urlString = url.isEmpty ? nil : url
        gift.price = Self.parsePrice(priceText, locale: locale)
        gift.quantity = quantity > 1 ? quantity : nil
        gift.occasionChoice = occasion
        let note = occasionNote.trimmingCharacters(in: .whitespacesAndNewlines)
        gift.occasionNote = occasion == nil || note.isEmpty ? nil : note
        gift.giftDate = hasGiftDate ? giftDate : nil
        gift.recipients = Person.sorted(Array(recipients), by: .name)
        // Recipients don't chip in for their own gift.
        gift.contributors = Array(contributors.subtracting(recipients))
        // Set last, so marking a gift "Verschenkt" without a date fills in today.
        gift.status = status
    }

    /// Reads a price typed in the user's locale, e.g. "34,50" in German. Empty, invalid or negative input gives `nil`.
    static func parsePrice(_ text: String, locale: Locale = .current) -> Decimal? {
        let cleaned = text.replacingOccurrences(of: "€", with: "").trimmingCharacters(in: .whitespaces)
        guard !cleaned.isEmpty,
              let price = try? Decimal(cleaned, format: .number.locale(locale)),
              price >= 0
        else { return nil }
        return price
    }

    static func priceText(for price: Decimal, locale: Locale = .current) -> String {
        price.formatted(.number.grouping(.never).precision(.fractionLength(0...2)).locale(locale))
    }
}
