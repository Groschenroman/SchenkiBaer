import Testing
@testable import SchenkiBaer

@MainActor
struct RouteTests {
    @Test func goingToAnOpenPageGoesBackToIt() {
        let gift = Gift(title: "Buch")
        let other = Gift(title: "Schal")
        let anna = Person(name: "Anna")
        let ben = Person(name: "Ben")

        // Gift → person → the same gift: back to the first gift.
        #expect(Route.removingLoops([.gift(gift), .person(anna), .gift(gift)]) == [.gift(gift)])
        // Person → gift → the same person.
        #expect(Route.removingLoops([.person(anna), .gift(gift), .person(anna)]) == [.person(anna)])
        // Longer loops too.
        #expect(Route.removingLoops([.gift(gift), .person(anna), .gift(other), .person(ben), .gift(gift)]) == [.gift(gift)])
    }

    @Test func newPagesAreAdded() {
        let gift = Gift(title: "Buch")
        let other = Gift(title: "Schal")
        let anna = Person(name: "Anna")
        #expect(Route.removingLoops([.gift(gift), .person(anna), .gift(other)]) == [.gift(gift), .person(anna), .gift(other)])
        #expect(Route.removingLoops([]) == [])
    }
}
