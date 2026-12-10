import Foundation
import SwiftData

@Model
final class Gift {
    // Every property has a default or is optional so the model stays CloudKit-compatible.
    var title: String = ""
    var notes: String = ""
    @Attribute(.externalStorage) var photoData: Data?
    var urlString: String?
    /// Price in Euro, for one piece when the gift has a `quantity`.
    var price: Decimal?
    /// How many pieces the gift has, e.g. three pairs of socks. `nil` means one.
    var quantity: Int?
    var statusRaw: String = GiftStatus.idea.rawValue
    var occasionRaw: String?
    /// Set instead of `occasionRaw` when the occasion is one the user added. Use `occasionChoice` to keep the two apart.
    var customOccasion: CustomOccasion?
    /// Free text for the occasion, e.g. "Abschied" when the occasion is `.other`.
    var occasionNote: String?
    /// When the gift was or will be given. Used to sort received gifts by year.
    var giftDate: Date?
    var createdAt: Date = Date.now

    /// The people who receive the gift, e.g. both when it's for a couple.
    @Relationship(inverse: \Person.giftsReceived) var recipients: [Person]? = []
    /// People who give the gift together.
    @Relationship(inverse: \Person.contributedGifts) var contributors: [Person]? = []
    /// The single recipient gifts had before they could have several. Kept so existing databases still open;
    /// `LegacyRecipients.move(in:)` moves it into `recipients` at launch. Don't use it otherwise.
    @Relationship(originalName: "recipient", inverse: \Person.legacyReceivedGifts) var legacyRecipient: Person?

    init(title: String, status: GiftStatus = .idea, recipients: [Person] = []) {
        self.title = title
        self.statusRaw = status.rawValue
        self.recipients = recipients
    }

    var status: GiftStatus {
        get { GiftStatus(storedValue: statusRaw) }
        set {
            statusRaw = newValue.rawValue
            if newValue == .given, giftDate == nil {
                giftDate = .now
            }
        }
    }

    var occasion: Occasion? {
        get { occasionRaw.flatMap(Occasion.init(rawValue:)) }
        set { occasionRaw = newValue?.rawValue }
    }

    /// The built-in or custom occasion. Setting it clears the other kind.
    var occasionChoice: OccasionChoice? {
        get {
            if let customOccasion { return .custom(customOccasion) }
            return occasion.map(OccasionChoice.builtIn)
        }
        set {
            switch newValue {
            case .builtIn(let builtIn):
                occasion = builtIn
                customOccasion = nil
            case .custom(let custom):
                occasion = nil
                customOccasion = custom
            case nil:
                occasion = nil
                customOccasion = nil
            }
        }
    }

    /// The price of all pieces together.
    var totalPrice: Decimal? {
        price.map { $0 * Decimal(quantity ?? 1) }
    }

    /// The website as a URL. Adds `https://` when the user typed only a domain.
    var url: URL? {
        guard let text = urlString?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            return nil
        }
        let withScheme = text.contains("://") ? text : "https://\(text)"
        guard let url = URL(string: withScheme), url.host() != nil else { return nil }
        return url
    }
}
