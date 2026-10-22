import Testing
@testable import SchenkiBaer

struct SearchCompletionTests {
    private let candidates = ["Kochbuch „Levante“", "Konzertkarten", "Anna Schmidt", "Weihnachten", "Wollschal", "Koch-Kurs"]

    @Test func suggestsEntriesWithAWordStartingWithTheQuery() {
        #expect(SearchCompletion.suggestions(for: "ko", from: candidates) == ["Koch-Kurs", "Kochbuch „Levante“", "Konzertkarten"])
        #expect(SearchCompletion.suggestions(for: "schm", from: candidates) == ["Anna Schmidt"])
        #expect(SearchCompletion.suggestions(for: "kurs", from: candidates) == ["Koch-Kurs"])
        #expect(SearchCompletion.suggestions(for: "anna sch", from: candidates) == ["Anna Schmidt"])
    }

    @Test func entriesStartingWithTheQueryComeFirst() {
        let suggestions = SearchCompletion.suggestions(for: "le", from: ["Kochbuch „Levante“", "Lego"])
        #expect(suggestions == ["Lego", "Kochbuch „Levante“"])
    }

    @Test func ignoresCaseAndAccents() {
        #expect(SearchCompletion.suggestions(for: "WEIH", from: candidates) == ["Weihnachten"])
        #expect(SearchCompletion.suggestions(for: "ee", from: ["Éemnes"]) == ["Éemnes"])
    }

    @Test func leavesOutEmptyQueriesCompleteMatchesAndDuplicates() {
        #expect(SearchCompletion.suggestions(for: " ", from: candidates).isEmpty)
        #expect(SearchCompletion.suggestions(for: "wollschal", from: candidates).isEmpty)
        #expect(SearchCompletion.suggestions(for: "an", from: ["Anna", "anna", "Anton"]) == ["Anna", "Anton"])
    }

    @Test func showsAtMostTheLimit() {
        let many = (1...10).map { "Geschenk \($0)" }
        #expect(SearchCompletion.suggestions(for: "ge", from: many).count == 5)
    }
}
