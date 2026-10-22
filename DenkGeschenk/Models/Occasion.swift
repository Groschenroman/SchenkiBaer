import Foundation

/// The reason for a gift. Raw values are stored in the database, so never rename them.
/// The order of the cases is the order in the occasion picker.
nonisolated enum Occasion: String, CaseIterable, Identifiable, Codable {
    // Personal occasions
    case birthday
    case wedding
    case anniversary
    case housewarming
    case barBatMitzvah
    // Holidays
    case christmas
    case easter
    case hanukkah
    case purim
    case eidAlFitr
    case eidAlAdha
    case newroz

    case other

    /// Groups the occasions in the picker.
    enum Category: CaseIterable {
        case personal
        case holiday
        case other
    }

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .birthday: "Geburtstag"
        case .wedding: "Hochzeit"
        case .anniversary: "Jahrestag"
        case .housewarming: "Einzug"
        case .barBatMitzvah: "Bar/Bat Mizwa"
        case .christmas: "Weihnachten"
        case .easter: "Ostern"
        case .hanukkah: "Chanukka"
        case .purim: "Purim"
        case .eidAlFitr: "Zuckerfest"
        case .eidAlAdha: "Opferfest"
        case .newroz: "Newroz"
        case .other: "Sonstiges"
        }
    }

    var category: Category {
        switch self {
        case .birthday, .wedding, .anniversary, .housewarming, .barBatMitzvah: .personal
        case .christmas, .easter, .hanukkah, .purim, .eidAlFitr, .eidAlAdha, .newroz: .holiday
        case .other: .other
        }
    }
}
