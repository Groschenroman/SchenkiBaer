import SwiftUI

/// The app's color scheme setting. Raw values are stored in `UserDefaults`, so never rename them.
enum Appearance: String, CaseIterable, Identifiable {
    case dark
    case light
    case automatic

    static let storageKey = "appearance"
    static let `default` = Appearance.dark

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .dark: "Dunkel"
        case .light: "Hell"
        case .automatic: "Automatisch"
        }
    }

    var systemImage: String {
        switch self {
        case .dark: "moon"
        case .light: "sun.max"
        case .automatic: "circle.lefthalf.filled"
        }
    }

    /// `nil` follows the iPhone's setting.
    var colorScheme: ColorScheme? {
        switch self {
        case .dark: .dark
        case .light: .light
        case .automatic: nil
        }
    }
}
