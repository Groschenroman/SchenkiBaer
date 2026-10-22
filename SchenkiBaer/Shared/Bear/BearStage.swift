import SwiftUI

/// Short appearances of the bear at the bottom of the screen, rising from behind the tab bar: a happy nod
/// for a newly saved gift, and handing over the present when a gift is given. Screens ask for one with
/// `play(_:)`; `BearStageView` performs it.
@Observable
final class BearStage {
    enum Act {
        /// Pops up, nods happily and ducks away again.
        case cheer
        /// Holds out the present and lets go of it, and the present floats away.
        case giveAway
    }

    private(set) var performance: (act: Act, start: Date)?

    /// Plays `act`, after `delay` (e.g. for a sheet to close first).
    func play(_ act: Act, after delay: TimeInterval = 0) {
        performance = (act, .now.addingTimeInterval(delay))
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
                let frame = timeline.value(time: context.date.timeIntervalSince(performance.start))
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
                try? await Task.sleep(for: .seconds(remaining))
                stage.finish(startedAt: performance.start)
            }
        }
    }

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
        case (.cheer, true): cheerFading
        case (.giveAway, true): giveAwayFading
        }
    }

    /// Up to the present, two happy nods with a big smile, and back down.
    private static let cheer = KeyframeTimeline(initialValue: Frame()) {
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

    private static let cheerFading = KeyframeTimeline(initialValue: Frame(hidden: 0.22, opacity: 0)) {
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
