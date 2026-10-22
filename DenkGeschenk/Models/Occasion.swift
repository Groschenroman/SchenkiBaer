import Foundation

/// The reason for a gift. Raw values are stored in the database, so never rename them.
nonisolated enum Occasion: String, CaseIterable, Identifiable, Codable {
    case birthday
    case christmas
    case wedding
    case anniversary
    case other

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .birthday: "Geburtstag"
        case .christmas: "Weihnachten"
        case .wedding: "Hochzeit"
        case .anniversary: "Jahrestag"
        case .other: "Sonstiges"
        }
    }
}
