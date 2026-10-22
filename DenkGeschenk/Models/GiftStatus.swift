import Foundation

/// Where a gift stands. Raw values are stored in the database, so never rename them.
nonisolated enum GiftStatus: String, CaseIterable, Identifiable, Codable {
    case idea
    case ordered
    case inProgress
    case ready
    case given

    var id: String { rawValue }

    /// Reads a stored raw value, including ones from older app versions. Unknown values become `.idea`.
    init(storedValue: String) {
        switch storedValue {
        // "Gekauft" was replaced by "Bestellt".
        case "bought": self = .ordered
        default: self = GiftStatus(rawValue: storedValue) ?? .idea
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .idea: "Idee"
        case .ordered: "Bestellt"
        case .inProgress: "In Arbeit"
        case .ready: "Bereit"
        case .given: "Verschenkt"
        }
    }

    var systemImage: String {
        switch self {
        case .idea: "lightbulb"
        case .ordered: "shippingbox"
        case .inProgress: "hammer"
        case .ready: "gift"
        case .given: "checkmark.seal"
        }
    }
}
