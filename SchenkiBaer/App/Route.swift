import SwiftUI

/// A page the gift and people tabs can open: a gift's or a person's.
enum Route: Hashable {
    case gift(Gift)
    case person(Person)

    /// The pages after going to `path`'s last page. If that page is already open further back, the app goes back
    /// to it instead of opening it again, so following links between a gift and its people never piles up pages:
    /// gift → person → the same gift returns to the first gift's page.
    nonisolated static func removingLoops(_ path: [Route]) -> [Route] {
        guard let last = path.last, let first = path.firstIndex(of: last), first < path.count - 1 else { return path }
        return Array(path[...first])
    }
}

extension Binding where Value == [Route] {
    /// The same path, but going to a page that's already open goes back to it (see `Route.removingLoops`).
    var withoutLoops: Binding<[Route]> {
        Binding {
            wrappedValue
        } set: { path in
            wrappedValue = Route.removingLoops(path)
        }
    }
}

extension View {
    /// The pages a gift or people tab can open. With `cardTransition`, a gift's page grows out of its card.
    func routeDestinations(cardTransition: Namespace.ID? = nil) -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .gift(let gift):
                if let cardTransition {
                    GiftDetailView(gift: gift)
                        .navigationTransition(.zoom(sourceID: gift.persistentModelID, in: cardTransition))
                } else {
                    GiftDetailView(gift: gift)
                }
            case .person(let person):
                PersonDetailView(person: person)
            }
        }
    }
}
