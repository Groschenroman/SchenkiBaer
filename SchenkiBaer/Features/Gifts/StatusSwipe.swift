import SwiftUI
import UIKit

/// Swiping a gift in the list to the right reveals round buttons for its other statuses.
enum StatusSwipe {
    enum Action: Equatable {
        case reveal
        case hide
    }

    /// What a finished drag on a row means. Only clearly horizontal drags count, so scrolling keeps working.
    static func action(for translation: CGSize, isRevealed: Bool) -> Action? {
        guard abs(translation.width) > abs(translation.height) * 1.5 else { return nil }
        if !isRevealed, translation.width > 50 { return .reveal }
        if isRevealed, translation.width < -30 { return .hide }
        return nil
    }

    /// Whether a swipe that starts with `velocity` belongs to the status buttons. Everything else is left to
    /// the list, so scrolling and the system's swipe-to-delete keep working.
    static func shouldBegin(velocity: CGPoint, isRevealed: Bool) -> Bool {
        guard abs(velocity.x) > abs(velocity.y) * 1.5 else { return false }
        return isRevealed ? velocity.x < 0 : velocity.x > 0
    }
}

/// A pan recognizer for the status swipe. It's UIKit rather than a SwiftUI `DragGesture`, because only a
/// UIKit recognizer can decline a swipe before it starts; a `DragGesture` on a row blocks swipe-to-delete.
struct StatusSwipeGesture: UIGestureRecognizerRepresentable {
    let isRevealed: Bool
    let onAction: (StatusSwipe.Action) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: UIPanGestureRecognizer, context: Context) {
        context.coordinator.isRevealed = isRevealed
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        guard recognizer.state == .ended else { return }
        let translation = recognizer.translation(in: recognizer.view)
        let size = CGSize(width: translation.x, height: translation.y)
        if let action = StatusSwipe.action(for: size, isRevealed: isRevealed) {
            onAction(action)
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isRevealed = false

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            return StatusSwipe.shouldBegin(velocity: pan.velocity(in: pan.view), isRevealed: isRevealed)
        }
    }
}

/// One round button per status other than `current`, stacked next to the gift card.
struct StatusSwipeButtons: View {
    let current: GiftStatus
    let onSelect: (GiftStatus) -> Void

    var body: some View {
        VStack(spacing: 6) {
            ForEach(GiftStatus.allCases.filter { $0 != current }) { status in
                Button {
                    onSelect(status)
                } label: {
                    Image(systemName: status.systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        // Black on the light dark-mode violet, white on the darker light-mode violet: both readable.
                        .foregroundStyle(Color(.systemBackground))
                        .frame(width: 44, height: 44)
                        .background(.tint, in: Circle())
                }
                // Borderless, so each button gets its own taps instead of the whole row.
                .buttonStyle(.borderless)
                .accessibilityLabel(Text(status.title))
            }
        }
    }
}

#Preview {
    StatusSwipeButtons(current: .idea) { _ in }
        .padding()
}
