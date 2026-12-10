import SwiftUI

extension GiftDue {
    /// Short, for the gift cards: "24. Dez.", with the year when it isn't this year's, and "ca." before a
    /// date that may be off by a day.
    func shortText(now: Date = .now, calendar: Calendar = .current) -> String {
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let text = sameYear
            ? date.formatted(.dateTime.day().month(.abbreviated))
            : date.formatted(.dateTime.day().month(.abbreviated).year())
        return isApproximate ? String(localized: "ca. \(text)") : text
    }

    /// Long, for the gift's page: "24. Dezember 2026".
    var longText: String {
        let text = date.formatted(.dateTime.day().month(.wide).year())
        return isApproximate ? String(localized: "ca. \(text)") : text
    }

    /// Where an automatic date comes from, e.g. "Nächster Geburtstag"; `nil` for the gift's own date.
    var sourceTitle: LocalizedStringResource? {
        switch source {
        case .own: nil
        case .birthday: "Nächster Geburtstag"
        case .holiday(let occasion): "Nächstes \(String(localized: occasion.title))"
        }
    }
}
