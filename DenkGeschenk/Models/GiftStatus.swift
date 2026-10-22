import Foundation

/// Where a gift stands. Raw values are stored in the database, so never rename them.
nonisolated enum GiftStatus: String, CaseIterable, Identifiable, Codable {
    case idea
    case bought
    case ready
    case given

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .idea: "Idee"
        case .bought: "Gekauft"
        case .ready: "Bereit"
        case .given: "Verschenkt"
        }
    }

    var systemImage: String {
        switch self {
        case .idea: "lightbulb"
        case .bought: "bag"
        case .ready: "gift"
        case .given: "checkmark.seal"
        }
    }
}
