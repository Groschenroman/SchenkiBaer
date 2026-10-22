import Foundation
import SwiftData

/// An occasion the user added themselves, e.g. "Schulanfang".
@Model
final class CustomOccasion {
    // Every property has a default or is optional so the model stays CloudKit-compatible.
    var name: String = ""
    var createdAt: Date = Date.now
    /// Position in menus once the user sorted the occasions themselves; `nil` means alphabetical.
    var sortIndex: Int?

    /// Gifts for this occasion. Deleting the occasion leaves them without one.
    @Relationship(deleteRule: .nullify, inverse: \Gift.customOccasion) var gifts: [Gift]? = []

    init(name: String) {
        self.name = name
    }
}
