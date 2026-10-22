import Foundation
import Testing
@testable import DenkGeschenk

/// Checks that the String Catalog is wired up: German is the source, English comes from the catalog.
@MainActor
struct LocalizationTests {
    let german = Locale(identifier: "de")
    let english = Locale(identifier: "en")

    func string(_ resource: LocalizedStringResource, locale: Locale) -> String {
        var resource = resource
        resource.locale = locale
        return String(localized: resource)
    }

    @Test func appIsLocalizedInGermanAndEnglish() {
        #expect(Bundle.main.localizations.contains("de"))
        #expect(Bundle.main.localizations.contains("en"))
    }

    @Test func statusTitles() {
        #expect(GiftStatus.allCases.map { string($0.title, locale: german) } == ["Idee", "Bestellt", "In Arbeit", "Bereit", "Verschenkt"])
        #expect(GiftStatus.allCases.map { string($0.title, locale: english) } == ["Idea", "Ordered", "In Progress", "Ready", "Given"])
    }

    @Test func occasionTitles() {
        #expect(
            Occasion.allCases.map { string($0.title, locale: english) }
                == [
                    "Birthday", "Wedding", "Anniversary", "Housewarming", "Bar/Bat Mitzvah", "First Day of School", "Exam", "Thank You",
                    "Christmas", "Easter", "Hanukkah", "Purim", "Eid al-Fitr", "Eid al-Adha", "Newroz", "Other",
                ]
        )
    }

    @Test func daysUntilBirthdayUsesPlurals() {
        func days(_ count: Int, _ locale: Locale) -> String {
            string("in \(count) Tagen", locale: locale)
        }
        #expect(days(1, german) == "in 1 Tag")
        #expect(days(12, german) == "in 12 Tagen")
        #expect(days(1, english) == "in 1 day")
        #expect(days(12, english) == "in 12 days")
    }
}
