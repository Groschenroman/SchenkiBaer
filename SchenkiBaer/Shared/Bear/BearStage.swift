import SwiftUI

/// Short appearances of the bear at the bottom of the screen, rising from behind the tab bar: a happy nod for a
/// new gift idea, and one act for each other status a gift moves to. Screens ask for one with
/// `play(_:)`; `BearStageView` performs it.
@Observable
final class BearStage {
    enum Act {
        /// Pops up with its paws clasped, nods happily and ducks away again.
        case cheer
        /// Holds out the present and lets go of it, and the present floats away.
        case giveAway
        /// Salutes with a wink, as if taking an order: "Understood!"
        case salute
        /// Sweating at work, wipes its forehead with the back of the paw that holds a hammer.
        case wipe
        /// Fists under the chin, eyes shut, blushing and wriggling: can't wait.
        case blush

        /// The act for a gift that has just been given `status`.
        init(_ status: GiftStatus) {
            switch status {
            case .idea: self = .cheer
            case .ordered: self = .salute
            case .inProgress: self = .wipe
            case .ready: self = .blush
            case .given: self = .giveAway
            }
        }
    }

    private(set) var performance: (act: Act, start: Date)?

    /// Whether the scene at the end of the gift list is in view (and can move). Its bear then reacts to an act
    /// in place of the stage's, so there's never a second bear rising next to it.
    var sceneIsVisible = false
    /// The latest act for the scene's bear to react to (see `WrappingBearScene`).
    private(set) var sceneCue: (act: Act, start: Date)?

    /// Plays `act`, after `delay` (e.g. for a sheet to close first): at the bottom of the screen, or, while
    /// the scene at the end of the gift list is in view, by the bear in it.
    func play(_ act: Act, after delay: TimeInterval = 0) {
        let start = Date.now.addingTimeInterval(delay)
        if sceneIsVisible {
            sceneCue = (act, start)
        } else {
            performance = (act, start)
        }
    }

    fileprivate func finish(startedAt start: Date) {
        if performance?.start == start {
            performance = nil
        }
    }
}

/// Performs the stage's acts at the bottom of the screen. With Reduce Motion the bear fades in and out
/// instead of moving, and the given present fades away.
struct BearStageView: View {
    let stage: BearStage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let performance = stage.performance {
            let timeline = Self.timeline(for: performance.act, reduceMotion: reduceMotion)
            TimelineView(.animation) { context in
                let frame = timeline.value(time: Self.heldTime ?? context.date.timeIntervalSince(performance.start))
                BearFigure(pose: frame.pose)
                    .visualEffect { content, geometry in
                        content.offset(y: frame.hidden * geometry.size.height)
                    }
                    .opacity(frame.opacity)
            }
            .frame(height: 170)
            // Hidden below the bottom edge, but free to float above the top one.
            .mask(alignment: .bottom) {
                Rectangle().frame(width: 2000, height: 2000)
            }
            .allowsHitTesting(false)
            .task(id: performance.start) {
                let remaining = performance.start.timeIntervalSinceNow + timeline.duration
                // Every tab has a stage view, and iOS cancels this task right away in hidden tabs. Only a wait
                // that ran out may end the act; a cancelled one would end it before the visible tab showed it.
                do {
                    try await Task.sleep(for: .seconds(remaining))
                } catch {
                    return
                }
                // A held act stays on screen.
                if Self.heldTime != nil { return }
                stage.finish(startedAt: performance.start)
            }
        }
    }

    /// For the App Store screenshots: launching with "-showcaseBlushingBear 1.0" plays the blushing act right away,
    /// held at that second (see ContentView), so the screenshot of a swiped card shows the bear too.
    static let heldTime: TimeInterval? = {
        #if DEBUG
        // Launch arguments arrive as text.
        UserDefaults.standard.string(forKey: "showcaseBlushingBear").flatMap(TimeInterval.init)
        #else
        nil
        #endif
    }()

    /// One moment of an act: the bear's pose, how much of it is hidden below the edge, and its opacity.
    nonisolated struct Frame {
        var pose = BearPose()
        var hidden: CGFloat = 1
        var opacity: Double = 1
    }

    private static func timeline(for act: BearStage.Act, reduceMotion: Bool) -> KeyframeTimeline<Frame> {
        switch (act, reduceMotion) {
        case (.cheer, false): cheer
        case (.giveAway, false): giveAway
        case (.salute, false): salute
        case (.wipe, false): wipe
        case (.blush, false): blush
        case (.cheer, true): cheerFading
        case (.giveAway, true): giveAwayFading
        case (.salute, true): fading(to: BearPoseCatalog.salute)
        case (.wipe, true): fading(to: BearPoseCatalog.wipe)
        case (.blush, true): fading(to: BearPoseCatalog.blush)
        }
    }

    /// With Reduce Motion: fades in already in `pose`, and out again.
    private static func fading(to pose: BearPose) -> KeyframeTimeline<Frame> {
        KeyframeTimeline(initialValue: Frame(pose: pose, hidden: 0.22, opacity: 0)) {
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.3)
                LinearKeyframe(1, duration: 1.6)
                LinearKeyframe(0, duration: 0.3)
            }
        }
    }

    /// Up, the right paw goes around the head to the brow in a salute, with a little flick, and back down.
    private static let salute = KeyframeTimeline(initialValue: Frame(pose: .emptyPawed)) {
        KeyframeTrack(\.hidden) {
            SpringKeyframe(0.22, duration: 0.5, spring: .bouncy)
            LinearKeyframe(0.22, duration: 1.5)
            CubicKeyframe(1, duration: 0.4)
        }
        KeyframeTrack(\.pose.rightPaw.dx) {
            LinearKeyframe(0, duration: 0.5)
            CubicKeyframe(110, duration: 0.2)
            CubicKeyframe(45, duration: 0.2)
            LinearKeyframe(45, duration: 0.55)
            CubicKeyframe(130, duration: 0.15)
            LinearKeyframe(130, duration: 0.12)
            CubicKeyframe(110, duration: 0.25)
            CubicKeyframe(0, duration: 0.25)
        }
        KeyframeTrack(\.pose.rightPaw.dy) {
            LinearKeyframe(0, duration: 0.5)
            CubicKeyframe(-420, duration: 0.2)
            CubicKeyframe(-665, duration: 0.2)
            LinearKeyframe(-665, duration: 0.55)
            CubicKeyframe(-700, duration: 0.15)
            LinearKeyframe(-700, duration: 0.12)
            CubicKeyframe(-420, duration: 0.25)
            CubicKeyframe(0, duration: 0.25)
        }
        KeyframeTrack(\.pose.rightPaw.angle) {
            LinearKeyframe(0, duration: 0.5)
            CubicKeyframe(-30, duration: 0.2)
            CubicKeyframe(-55, duration: 0.2)
            LinearKeyframe(-55, duration: 0.55)
            CubicKeyframe(-25, duration: 0.15)
            LinearKeyframe(-25, duration: 0.12)
            CubicKeyframe(-20, duration: 0.25)
            CubicKeyframe(0, duration: 0.25)
        }
        KeyframeTrack(\.pose.headTilt) {
            LinearKeyframe(0, duration: 0.7)
            CubicKeyframe(-4, duration: 0.2)
            LinearKeyframe(-4, duration: 0.8)
            CubicKeyframe(0, duration: 0.3)
        }
        KeyframeTrack(\.pose.browLift) {
            LinearKeyframe(0, duration: 0.7)
            CubicKeyframe(-0.008, duration: 0.2)
            LinearKeyframe(-0.008, duration: 0.8)
            CubicKeyframe(0, duration: 0.3)
        }
        // A wink with the eye away from the saluting paw, once the paw is at the brow.
        KeyframeTrack(\.pose.wink) {
            LinearKeyframe(0, duration: 0.95)
            CubicKeyframe(1, duration: 0.12)
            LinearKeyframe(1, duration: 0.45)
            CubicKeyframe(0, duration: 0.15)
        }
    }

    /// Up with a hammer in the paw and sweat running down the forehead; the back of the paw wipes it off, from
    /// right to left, and back down.
    private static let wipe = KeyframeTimeline(initialValue: Frame(pose: BearPose(presentOpacity: 0, hammerOpacity: 1))) {
        KeyframeTrack(\.hidden) {
            SpringKeyframe(0.22, duration: 0.5, spring: .bouncy)
            LinearKeyframe(0.22, duration: 3.75)
            CubicKeyframe(1, duration: 0.4)
        }
        // The drops run down until the paw, on its way back across the forehead, wipes them off.
        KeyframeTrack(\.pose.sweatOpacity) {
            LinearKeyframe(0, duration: 0.4)
            CubicKeyframe(1, duration: 0.2)
            LinearKeyframe(1, duration: 2.15)
            CubicKeyframe(0, duration: 0.4)
        }
        KeyframeTrack(\.pose.sweat) {
            LinearKeyframe(0, duration: 0.4)
            LinearKeyframe(0.55, duration: 2.3)
        }
        KeyframeTrack(\.pose.browLift) {
            LinearKeyframe(0, duration: 0.4)
            CubicKeyframe(0.008, duration: 0.3)
            LinearKeyframe(0.008, duration: 2.35)
            CubicKeyframe(0, duration: 0.4)
        }
        // Up past the right of the head to the forehead's far side, slowly across to the left, back across to
        // the right, wiping the sweat off, and down.
        KeyframeTrack(\.pose.rightPaw.dx) {
            LinearKeyframe(0, duration: 1.2)
            CubicKeyframe(110, duration: 0.35)
            CubicKeyframe(60, duration: 0.35)
            CubicKeyframe(-320, duration: 0.75)
            CubicKeyframe(60, duration: 0.6)
            CubicKeyframe(80, duration: 0.3)
            CubicKeyframe(0, duration: 0.4)
        }
        KeyframeTrack(\.pose.rightPaw.dy) {
            LinearKeyframe(0, duration: 1.2)
            CubicKeyframe(-420, duration: 0.35)
            CubicKeyframe(-690, duration: 0.35)
            CubicKeyframe(-680, duration: 0.75)
            CubicKeyframe(-685, duration: 0.6)
            CubicKeyframe(-420, duration: 0.3)
            CubicKeyframe(0, duration: 0.4)
        }
        // The hammer turns with the fist: on the way up its head comes round past the mouth, and for the
        // wipe, the fist turned palm down, it hangs almost head down.
        KeyframeTrack(\.pose.rightPaw.angle) {
            LinearKeyframe(0, duration: 1.2)
            CubicKeyframe(-70, duration: 0.35)
            CubicKeyframe(-170, duration: 0.35)
            LinearKeyframe(-170, duration: 1.35)
            CubicKeyframe(-70, duration: 0.3)
            CubicKeyframe(0, duration: 0.4)
        }
    }

    /// Up, fists to the chin, eyes shut, blushing and wriggling with delight, and back down.
    private static let blush = KeyframeTimeline(initialValue: Frame(pose: .emptyPawed)) {
        KeyframeTrack(\.hidden) {
            SpringKeyframe(0.22, duration: 0.5, spring: .bouncy)
            LinearKeyframe(0.22, duration: 1.25)
            CubicKeyframe(1, duration: 0.4)
        }
        // The fists go to the chin while the bear is still coming up.
        KeyframeTrack(\.pose.leftPaw) {
            LinearKeyframe(PawPose(), duration: 0.3)
            CubicKeyframe(PawPose(dx: 125, dy: -330, angle: 20, size: 0.75), duration: 0.3)
            LinearKeyframe(PawPose(dx: 125, dy: -330, angle: 20, size: 0.75), duration: 0.85)
            CubicKeyframe(PawPose(), duration: 0.3)
        }
        KeyframeTrack(\.pose.rightPaw) {
            LinearKeyframe(PawPose(), duration: 0.3)
            CubicKeyframe(PawPose(dx: -125, dy: -330, angle: -20, size: 0.75), duration: 0.3)
            LinearKeyframe(PawPose(dx: -125, dy: -330, angle: -20, size: 0.75), duration: 0.85)
            CubicKeyframe(PawPose(), duration: 0.3)
        }
        KeyframeTrack(\.pose.eyeOpenness) {
            LinearKeyframe(1, duration: 0.45)
            CubicKeyframe(0.05, duration: 0.15)
            LinearKeyframe(0.05, duration: 0.8)
            CubicKeyframe(1, duration: 0.15)
        }
        KeyframeTrack(\.pose.squint) {
            LinearKeyframe(0, duration: 0.45)
            CubicKeyframe(0.012, duration: 0.15)
            LinearKeyframe(0.012, duration: 0.8)
            CubicKeyframe(0, duration: 0.15)
        }
        KeyframeTrack(\.pose.blush) {
            LinearKeyframe(0, duration: 0.5)
            CubicKeyframe(1, duration: 0.25)
            LinearKeyframe(1, duration: 0.6)
            CubicKeyframe(0, duration: 0.3)
        }
        KeyframeTrack(\.pose.bodyWiggle) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(-3, duration: 0.12)
            CubicKeyframe(3, duration: 0.12)
            CubicKeyframe(-3, duration: 0.12)
            CubicKeyframe(3, duration: 0.12)
            CubicKeyframe(-2, duration: 0.12)
            CubicKeyframe(0, duration: 0.12)
        }
    }

    /// Up with its paws clasped, two happy nods with a big smile, and back down.
    private static let cheer = KeyframeTimeline(initialValue: Frame(pose: BearPoseCatalog.clasped)) {
        KeyframeTrack(\.hidden) {
            SpringKeyframe(0.22, duration: 0.5, spring: .bouncy)
            LinearKeyframe(0.22, duration: 1.2)
            CubicKeyframe(1, duration: 0.4)
        }
        KeyframeTrack(\.pose.headLift) {
            LinearKeyframe(0, duration: 0.55)
            CubicKeyframe(0.018, duration: 0.15)
            CubicKeyframe(0, duration: 0.15)
            CubicKeyframe(0.018, duration: 0.15)
            CubicKeyframe(0, duration: 0.15)
        }
        KeyframeTrack(\.pose.squint) {
            LinearKeyframe(0, duration: 0.5)
            CubicKeyframe(0.012, duration: 0.15)
            LinearKeyframe(0.012, duration: 0.9)
            CubicKeyframe(0, duration: 0.2)
        }
        KeyframeTrack(\.pose.eyeOpenness) {
            LinearKeyframe(1, duration: 0.5)
            CubicKeyframe(0.6, duration: 0.15)
            LinearKeyframe(0.6, duration: 0.9)
            CubicKeyframe(1, duration: 0.2)
        }
    }

    /// Up with the present, holds it out, and lets go: the present comes toward the viewer and fades, as if
    /// handed over. Then back down.
    private static let giveAway = KeyframeTimeline(initialValue: Frame()) {
        KeyframeTrack(\.hidden) {
            SpringKeyframe(0.22, duration: 0.5, spring: .bouncy)
            LinearKeyframe(0.22, duration: 1.8)
            CubicKeyframe(1, duration: 0.4)
        }
        KeyframeTrack(\.pose.handsLift) {
            LinearKeyframe(0, duration: 0.5)
            SpringKeyframe(-0.05, duration: 0.4)
            LinearKeyframe(-0.05, duration: 0.3)
            SpringKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.pose.presentScale) {
            LinearKeyframe(1, duration: 0.5)
            SpringKeyframe(1.15, duration: 0.4)
            LinearKeyframe(1.15, duration: 0.3)
            CubicKeyframe(2.2, duration: 1.0)
        }
        KeyframeTrack(\.pose.presentFloat) {
            LinearKeyframe(0, duration: 1.2)
            CubicKeyframe(-0.12, duration: 1.0)
        }
        KeyframeTrack(\.pose.presentOpacity) {
            LinearKeyframe(1, duration: 1.5)
            LinearKeyframe(0, duration: 0.7)
        }
        KeyframeTrack(\.pose.pawsLift) {
            LinearKeyframe(0, duration: 1.3)
            SpringKeyframe(0.04, duration: 0.5)
        }
        KeyframeTrack(\.pose.squint) {
            LinearKeyframe(0, duration: 1.2)
            CubicKeyframe(0.012, duration: 0.2)
            LinearKeyframe(0.012, duration: 0.8)
        }
        KeyframeTrack(\.pose.eyeOpenness) {
            LinearKeyframe(1, duration: 1.2)
            CubicKeyframe(0.6, duration: 0.2)
            LinearKeyframe(0.6, duration: 0.8)
        }
    }

    private static let cheerFading = KeyframeTimeline(initialValue: Frame(pose: BearPoseCatalog.clasped, hidden: 0.22, opacity: 0)) {
        KeyframeTrack(\.opacity) {
            LinearKeyframe(1, duration: 0.3)
            LinearKeyframe(1, duration: 1.4)
            LinearKeyframe(0, duration: 0.3)
        }
    }

    private static let giveAwayFading = KeyframeTimeline(initialValue: Frame(hidden: 0.22, opacity: 0)) {
        KeyframeTrack(\.opacity) {
            LinearKeyframe(1, duration: 0.3)
            LinearKeyframe(1, duration: 1.8)
            LinearKeyframe(0, duration: 0.3)
        }
        KeyframeTrack(\.pose.presentOpacity) {
            LinearKeyframe(1, duration: 0.9)
            LinearKeyframe(0, duration: 0.6)
        }
    }
}
