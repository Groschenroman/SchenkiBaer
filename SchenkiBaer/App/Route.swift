import SwiftUI
import UIKit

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

/// The pages open in a gift or people tab. Pages usually open from the right; person pages open their gifts
/// as a step to the left instead, as gifts sit to the left of people in the app. Going back from such a page
/// is then a step to the right. So following the links between a gift and its people slides back and forth.
@MainActor @Observable
final class RouteNavigation {
    private(set) var path: [Route] = []
    /// The open pages that came in from the left.
    private var leftward: Set<Route> = []

    /// The path for the navigation stack. Going to a page that's already open goes back to it (see
    /// `Route.removingLoops`).
    var pathBinding: Binding<[Route]> {
        Binding { self.path } set: { self.go(to: $0) }
    }

    /// Opens `route` from the left. The navigation stack only slides new pages in from the right, so the page
    /// goes in unseen, and a picture of the current page slides away to the right above it.
    func openLeftward(_ route: Route) {
        guard !path.contains(route) else {
            go(to: path + [route])
            return
        }
        let slide = PageSlide(toward: .trailing)
        var unseen = Transaction()
        unseen.disablesAnimations = true
        withTransaction(unseen) {
            path.append(route)
        }
        leftward.insert(route)
        slide?.start()
    }

    /// Opens `route` from the right, or goes back to it if it's already open. Pages that can lead back to one
    /// that came in from the left use this rather than a navigation link: changing the path while a link
    /// pushes its page shows that page for a moment.
    func open(_ route: Route) {
        go(to: path + [route])
    }

    /// Whether `route`'s page came in from the left. Its back button then goes to the right.
    func isLeftward(_ route: Route) -> Bool {
        leftward.contains(route)
    }

    /// Back to the page before the current one.
    func goBack() {
        go(to: Array(path.dropLast()))
    }

    private func go(to newPath: [Route]) {
        let newPath = Route.removingLoops(newPath)
        // Leaving a page that came in from the left: it slides away to the left, the way it came, and the page
        // before comes in from the right.
        if newPath.count < path.count, let last = path.last, leftward.contains(last) {
            let slide = PageSlide(toward: .leading)
            var unseen = Transaction()
            unseen.disablesAnimations = true
            withTransaction(unseen) {
                path = newPath
            }
            slide?.start()
        } else {
            path = newPath
        }
        leftward.formIntersection(newPath)
    }
}

/// A picture of the page on screen, in its place, that slides away to one side while the page coming in below
/// follows from a little way off the other side, the way going back looks. None with Reduce Motion: the page
/// just changes.
@MainActor
private struct PageSlide {
    private let page: UIView
    private let picture: UIView
    private let edge: HorizontalEdge

    init?(toward edge: HorizontalEdge) {
        guard !UIAccessibility.isReduceMotionEnabled,
              let window = UIApplication.shared.connectedScenes.lazy.compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first,
              let navigation = window.rootViewController.flatMap(Self.visibleNavigation),
              let picture = navigation.view.snapshotView(afterScreenUpdates: false)
        else { return nil }
        page = navigation.view
        self.picture = picture
        self.edge = edge
        picture.frame = page.frame
        // Right above the page, so the tab bar stays on top.
        page.superview?.insertSubview(picture, aboveSubview: page)
    }

    func start() {
        let distance = edge == .trailing ? page.bounds.width : -page.bounds.width
        page.transform = CGAffineTransform(translationX: -distance / 3, y: 0)
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0) { [page, picture] in
            picture.transform = CGAffineTransform(translationX: distance, y: 0)
            page.transform = .identity
        } completion: { [picture] _ in
            picture.removeFromSuperview()
        }
    }

    /// The navigation of the tab on screen.
    private static func visibleNavigation(in controller: UIViewController) -> UINavigationController? {
        if let navigation = controller as? UINavigationController, navigation.view.window != nil {
            return navigation
        }
        let children = (controller as? UITabBarController)?.selectedViewController.map { [$0] } ?? controller.children
        return children.lazy.filter { $0.view.window != nil }.compactMap(visibleNavigation).first
    }
}

extension View {
    /// The pages a gift or people tab can open. With `cardTransition`, a gift's page grows out of its card.
    func routeDestinations(cardTransition: Namespace.ID? = nil) -> some View {
        navigationDestination(for: Route.self) { route in
            RoutePage(route: route, cardTransition: cardTransition)
        }
    }
}

/// A gift's or a person's page. One that came in from the left gets a back button that goes to the right.
private struct RoutePage: View {
    let route: Route
    let cardTransition: Namespace.ID?
    @Environment(RouteNavigation.self) private var navigation: RouteNavigation?

    var body: some View {
        let isLeftward = navigation?.isLeftward(route) ?? false
        page
            // The system's back button and edge swipe would slide the page away to the right.
            .navigationBarBackButtonHidden(isLeftward)
            .toolbar {
                if isLeftward {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Zurück", systemImage: "chevron.backward") {
                            navigation?.goBack()
                        }
                    }
                }
            }
    }

    @ViewBuilder
    private var page: some View {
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
