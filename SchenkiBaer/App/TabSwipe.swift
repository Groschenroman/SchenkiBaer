import SwiftUI
import UIKit

/// The app's tabs, in their order left to right.
enum AppTab: Int, CaseIterable {
    case gifts, people, settings
}

/// Lets a tab's page ask to slide to the neighboring tab: `onDrag` while the finger moves (the horizontal
/// distance so far), `onEnd` when it lifts (distance and speed).
struct TabSwiping {
    var onDrag: (CGFloat) -> Void = { _ in }
    var onEnd: (CGFloat, CGFloat) -> Void = { _, _ in }
}

extension EnvironmentValues {
    @Entry var tabSwiping = TabSwiping()
}

extension View {
    /// A horizontal swipe on the page's background, outside its rows, slides to the neighboring tab. Swipes
    /// on rows keep their own meaning (changing a gift's status, deleting). Rows that are only decoration,
    /// such as a hint below the cards, use this modifier themselves to count as background.
    func swipesBetweenTabs(isEnabled: Bool = true) -> some View {
        modifier(TabSwipeModifier(isEnabled: isEnabled))
    }
}

private struct TabSwipeModifier: ViewModifier {
    let isEnabled: Bool
    @Environment(\.tabSwiping) private var swiping

    func body(content: Content) -> some View {
        content.gesture(TabSwipeGesture(swiping: swiping, isEnabled: isEnabled))
    }
}

/// A UIKit pan recognizer rather than a SwiftUI `DragGesture`: only it can decline a swipe that starts on a
/// row, before it begins, so the rows' own swipes and the list's scrolling keep working.
private struct TabSwipeGesture: UIGestureRecognizerRepresentable {
    let swiping: TabSwiping
    let isEnabled: Bool

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: UIPanGestureRecognizer, context: Context) {
        recognizer.isEnabled = isEnabled
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        let translation = recognizer.translation(in: recognizer.view).x
        switch recognizer.state {
        case .changed:
            swiping.onDrag(translation)
        case .ended:
            swiping.onEnd(translation, recognizer.velocity(in: recognizer.view).x)
        case .cancelled, .failed:
            swiping.onEnd(0, 0)
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer, let view = pan.view, let window = view.window else { return false }
            let velocity = pan.velocity(in: view)
            guard abs(velocity.x) > abs(velocity.y) * 1.5 else { return false }
            // Only on the background: not when the swipe starts on a row.
            var hit = window.hitTest(pan.location(in: window), with: nil)
            while let current = hit, current !== view {
                if current is UICollectionViewCell || current is UITableViewCell { return false }
                hit = current.superview
            }
            return true
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            true
        }
    }
}
