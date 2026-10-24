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

/// Opens a page as a step to the left: it slides in from the left, like going back. Person pages open their
/// gifts this way, as gifts sit to the left of people in the app; gift pages open their people as usual, from
/// the right. Going back and forth between a gift and its people so slides back and forth.
struct LeftwardNavigation {
    var open: (Route) -> Void = { _ in }

    /// For a tab whose open pages are `path`. The new page takes the current one's place, and the current page
    /// slides away to the right. Navigation only slides in new pages from the right, so a picture of the
    /// current page does the sliding.
    init(path: Binding<[Route]>) {
        open = { route in
            guard !path.wrappedValue.isEmpty else {
                path.wrappedValue.append(route)
                return
            }
            // Already open further back: go back to it.
            if path.wrappedValue.contains(route) {
                path.wrappedValue = Route.removingLoops(path.wrappedValue + [route])
                return
            }
            let slide = PageSlide()
            var unseen = Transaction()
            unseen.disablesAnimations = true
            withTransaction(unseen) {
                path.wrappedValue[path.wrappedValue.count - 1] = route
            }
            slide?.start()
        }
    }

    init() {}
}

/// A picture of the page on screen, in its place, that slides away to the right while the page coming in below
/// follows from a little to the left, the way going back looks. None with Reduce Motion: the page just changes.
@MainActor
private struct PageSlide {
    private let page: UIView
    private let picture: UIView

    init?() {
        guard !UIAccessibility.isReduceMotionEnabled,
              let window = UIApplication.shared.connectedScenes.lazy.compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first,
              let navigation = window.rootViewController.flatMap(Self.visibleNavigation),
              let picture = navigation.view.snapshotView(afterScreenUpdates: false)
        else { return nil }
        page = navigation.view
        self.picture = picture
        picture.frame = page.frame
        // Right above the page, so the tab bar stays on top.
        page.superview?.insertSubview(picture, aboveSubview: page)
    }

    func start() {
        let width = page.bounds.width
        page.transform = CGAffineTransform(translationX: -width / 3, y: 0)
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0) { [page, picture] in
            picture.transform = CGAffineTransform(translationX: width, y: 0)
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

extension EnvironmentValues {
    @Entry var leftwardNavigation = LeftwardNavigation()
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
