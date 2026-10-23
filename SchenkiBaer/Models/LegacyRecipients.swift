import SwiftData

/// Gifts used to have a single recipient; now they can have several. Databases from before keep the old single
/// recipient in `Gift.legacyRecipient`, and this moves it into `Gift.recipients`.
enum LegacyRecipients {
    /// Moves every gift's old recipient into its recipients. Cheap once done: then no gift has one left.
    static func move(in context: ModelContext) {
        guard let gifts = try? context.fetch(FetchDescriptor<Gift>()) else { return }
        var moved = false
        for gift in gifts {
            guard let person = gift.legacyRecipient else { continue }
            if !(gift.recipients ?? []).contains(person) {
                gift.recipients = (gift.recipients ?? []) + [person]
            }
            gift.legacyRecipient = nil
            moved = true
        }
        if moved {
            try? context.save()
        }
    }
}
