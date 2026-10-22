import CoreGraphics
import Testing
@testable import DenkGeschenk

@MainActor
struct StatusSwipeTests {
    @Test func swipingRightRevealsTheButtons() {
        #expect(StatusSwipe.action(for: CGSize(width: 80, height: 5), isRevealed: false) == .reveal)
        #expect(StatusSwipe.action(for: CGSize(width: 80, height: 5), isRevealed: true) == nil)
    }

    @Test func swipingLeftHidesRevealedButtons() {
        #expect(StatusSwipe.action(for: CGSize(width: -40, height: 0), isRevealed: true) == .hide)
        #expect(StatusSwipe.action(for: CGSize(width: -40, height: 0), isRevealed: false) == nil)
    }

    @Test func shortOrMostlyVerticalDragsDoNothing() {
        #expect(StatusSwipe.action(for: CGSize(width: 30, height: 0), isRevealed: false) == nil)
        #expect(StatusSwipe.action(for: CGSize(width: 80, height: 70), isRevealed: false) == nil)
    }
}

@MainActor
struct StatusSwipeStartTests {
    @Test func onlyHorizontalSwipesInTheRightDirectionStart() {
        #expect(StatusSwipe.shouldBegin(velocity: CGPoint(x: 300, y: 20), isRevealed: false))
        #expect(!StatusSwipe.shouldBegin(velocity: CGPoint(x: -300, y: 20), isRevealed: false), "Left is swipe-to-delete")
        #expect(!StatusSwipe.shouldBegin(velocity: CGPoint(x: 100, y: 300), isRevealed: false), "Vertical is scrolling")
        #expect(StatusSwipe.shouldBegin(velocity: CGPoint(x: -300, y: 0), isRevealed: true))
        #expect(!StatusSwipe.shouldBegin(velocity: CGPoint(x: 300, y: 0), isRevealed: true))
    }
}
