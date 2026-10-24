import SwiftUI

/// The bear on the empty screens, with empty paws. It peeks in from below and, once fully in view, plays its
/// screen's little scene; after that it only blinks now and then. It giggles when tapped. Leaving the screen
/// and coming back plays the scene again. With Reduce Motion it fades in and keeps still; a tap then fades to
/// its giggling face and back.
struct LivelyBear: View {
    enum Scene {
        /// No gifts yet: ponders, one fist on its hip, scratching its head, one brow up, mouth twisted.
        case gifts
        /// No people yet: fists on its hips, turns its head to look out to one side, then all the way to the
        /// other, back to the viewer, and shrugs.
        case people
        /// Nothing with the chosen status: shakes its head, "No".
        case noMatches
    }

    let scene: Scene
    @State private var appearedAt: Date?
    @State private var blinks: [TimeInterval] = []
    @State private var giggledAt: Date?
    @State private var isGiggling = false
    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                ZStack {
                    BearFigure(pose: .emptyPawed)
                    BearFigure(pose: BearPose.emptyPawed.adding(Self.giggle.value(time: 0.3)))
                        .opacity(isGiggling ? 1 : 0)
                }
                .opacity(isShown ? 1 : 0)
            } else {
                TimelineView(.animation) { timeline in
                    let rise = riseOffset(at: timeline.date)
                    BearFigure(pose: pose(at: timeline.date))
                        .visualEffect { content, geometry in
                            content.offset(y: rise * geometry.size.height)
                        }
                }
                // The bear rises from below its own frame, as from behind an edge; it is cut off only there, so a
                // raised arm can reach past its frame.
                .mask(alignment: .bottom) {
                    Rectangle().frame(width: 2000, height: 2000)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: giggle)
        .onAppear {
            appearedAt = .now
            blinks = Self.blinkTimes(for: scene)
            withAnimation(.easeIn(duration: 0.4)) {
                isShown = true
            }
        }
    }

    private func giggle() {
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.25)) { isGiggling = true }
            Task {
                try? await Task.sleep(for: .seconds(0.8))
                withAnimation(.easeInOut(duration: 0.25)) { isGiggling = false }
            }
        } else {
            giggledAt = .now
        }
    }

    private func pose(at date: Date) -> BearPose {
        guard let appearedAt else { return .emptyPawed }
        let time = date.timeIntervalSince(appearedAt)
        let script = Self.script(for: scene)
        // The scene starts once the bear is fully in view, and ends in its last pose.
        var pose = script.value(time: min(max(0, time - Self.rise.duration), script.duration))
        pose.eyeOpenness = min(pose.eyeOpenness, Self.eyeOpenness(at: time, blinks: blinks))
        if let giggledAt {
            let giggleTime = date.timeIntervalSince(giggledAt)
            if giggleTime < Self.giggle.duration {
                pose = pose.adding(Self.giggle.value(time: giggleTime))
            }
        }
        return pose
    }

    /// How far below its resting place the bear is while peeking in, as a fraction of its height.
    private func riseOffset(at date: Date) -> CGFloat {
        guard let appearedAt else { return 1 }
        let time = date.timeIntervalSince(appearedAt)
        return time < Self.rise.duration ? Self.rise.value(time: time) : 0
    }

    // MARK: - Blinking

    /// The eyes' openness at `time`, given when blinks start.
    static func eyeOpenness(at time: TimeInterval, blinks: [TimeInterval]) -> CGFloat {
        let duration = 0.16
        guard let blink = blinks.last(where: { $0 <= time }), time - blink < duration else { return 1 }
        return 1 - sin((time - blink) / duration * .pi)
    }

    /// The scene's own blinks, then blinks at a natural pace once the scene is over.
    private static func blinkTimes(for scene: Scene) -> [TimeInterval] {
        let start = rise.duration
        let scripted: [TimeInterval]
        switch scene {
        // Twice while looking out to one side, three times to the other; both end blinking twice.
        case .gifts: scripted = [2.4, 2.7]
        case .people: scripted = [0.9, 1.15, 2.0, 2.28, 2.56, 5.1, 5.4]
        case .noMatches: scripted = []
        }
        return scripted.map { start + $0 } + naturalBlinks(after: start + script(for: scene).duration)
    }

    /// Blinks at a natural, random pace from a little after `start`: mostly every few seconds, sometimes after
    /// a long stare, sometimes twice in a row.
    static func naturalBlinks(after start: TimeInterval) -> [TimeInterval] {
        var times: [TimeInterval] = []
        var time = start + 1.5
        while time < 3600 {
            times.append(time)
            if Double.random(in: 0..<1) < 0.2 {
                times.append(time + 0.3)
            }
            time += min(1.2 - log(Double.random(in: 0.001..<1)) * 2.8, 10)
        }
        return times
    }

    // MARK: - Movements

    /// From below the frame up to its place, overshooting a little.
    private static let rise = KeyframeTimeline(initialValue: CGFloat(1)) {
        CubicKeyframe(-0.03, duration: 0.45)
        SpringKeyframe(0, duration: 0.35, spring: .bouncy)
    }

    private static func script(for scene: Scene) -> KeyframeTimeline<BearPose> {
        switch scene {
        case .gifts: giftsScript
        case .people: peopleScript
        case .noMatches: noMatchesScript
        }
    }

    /// Ponders for two seconds: one fist on its hip, it scratches the side of its head with the other paw, one
    /// brow raised, eyes up, mouth twisted to one side; then goes straight back to standing still.
    // Eased, not cubic, keyframes: cubic ones overshoot around a hold, and the head would wobble on its way
    // back to the final posture.
    private static let giftsScript = KeyframeTimeline(initialValue: BearPose.emptyPawed) {
        KeyframeTrack(\.leftPaw) {
            LinearKeyframe(BearPoseCatalog.ponder.leftPaw, duration: 0.4, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.leftPaw, duration: 1.2)
            LinearKeyframe(PawPose(), duration: 0.3, timingCurve: .easeInOut)
        }
        // Up to the side of the head, a few little scratches, and straight back down.
        KeyframeTrack(\.rightPaw) {
            LinearKeyframe(BearPoseCatalog.ponder.rightPaw, duration: 0.4, timingCurve: .easeInOut)
            LinearKeyframe(Self.scratch, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.rightPaw, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(Self.scratch, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.rightPaw, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(Self.scratch, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.rightPaw, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(Self.scratch, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.rightPaw, duration: 0.15, timingCurve: .easeInOut)
            LinearKeyframe(PawPose(), duration: 0.3, timingCurve: .easeInOut)
        }
        KeyframeTrack(\.browRightLift) {
            LinearKeyframe(BearPoseCatalog.ponder.browRightLift, duration: 0.35, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.browRightLift, duration: 1.25)
            LinearKeyframe(0, duration: 0.3, timingCurve: .easeInOut)
        }
        KeyframeTrack(\.lookDown) {
            LinearKeyframe(BearPoseCatalog.ponder.lookDown, duration: 0.35, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.lookDown, duration: 1.25)
            LinearKeyframe(0, duration: 0.3, timingCurve: .easeInOut)
        }
        KeyframeTrack(\.look) {
            LinearKeyframe(BearPoseCatalog.ponder.look, duration: 0.35, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.look, duration: 1.25)
            LinearKeyframe(0, duration: 0.3, timingCurve: .easeInOut)
        }
        KeyframeTrack(\.mouthTwist) {
            LinearKeyframe(BearPoseCatalog.ponder.mouthTwist, duration: 0.35, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.mouthTwist, duration: 1.25)
            LinearKeyframe(0, duration: 0.3, timingCurve: .easeInOut)
        }
        KeyframeTrack(\.headTilt) {
            LinearKeyframe(BearPoseCatalog.ponder.headTilt, duration: 0.35, timingCurve: .easeInOut)
            LinearKeyframe(BearPoseCatalog.ponder.headTilt, duration: 1.25)
            LinearKeyframe(0, duration: 0.3, timingCurve: .easeInOut)
        }
    }

    /// The scratching paw at the top of a stroke.
    private static let scratch = PawPose(dx: 76, dy: -638, angle: -42)

    /// Puts its fists on its hips and turns its head to look out to the left, in profile, blinking twice; then
    /// all the way round to the right, blinking three times; back to the viewer; and shrugs.
    private static let peopleScript = KeyframeTimeline(initialValue: BearPose.emptyPawed) {
        KeyframeTrack(\.leftPaw) {
            CubicKeyframe(BearPoseCatalog.akimbo.leftPaw, duration: 0.5)
            LinearKeyframe(BearPoseCatalog.akimbo.leftPaw, duration: 2.7)
            SpringKeyframe(BearPoseCatalog.shrug.leftPaw, duration: 0.5, spring: .bouncy)
            LinearKeyframe(BearPoseCatalog.shrug.leftPaw, duration: 0.6)
            CubicKeyframe(PawPose(), duration: 0.5)
        }
        KeyframeTrack(\.rightPaw) {
            CubicKeyframe(BearPoseCatalog.akimbo.rightPaw, duration: 0.5)
            LinearKeyframe(BearPoseCatalog.akimbo.rightPaw, duration: 2.7)
            SpringKeyframe(BearPoseCatalog.shrug.rightPaw, duration: 0.5, spring: .bouncy)
            LinearKeyframe(BearPoseCatalog.shrug.rightPaw, duration: 0.6)
            CubicKeyframe(PawPose(), duration: 0.5)
        }
        // Quick turns between the looks; eased, as cubic keyframes would swing past the profile at this pace.
        KeyframeTrack(\.headTurn) {
            LinearKeyframe(0, duration: 0.5)
            LinearKeyframe(-1, duration: 0.35, timingCurve: .easeInOut)
            LinearKeyframe(-1, duration: 0.5)
            LinearKeyframe(1, duration: 0.55, timingCurve: .easeInOut)
            LinearKeyframe(1, duration: 1.0)
            LinearKeyframe(0, duration: 0.3, timingCurve: .easeInOut)
        }
        Self.shrugHead(after: 3.2)
    }

    /// Shakes its head a few times, a little less each time, and stands still again.
    private static let noMatchesScript = KeyframeTimeline(initialValue: BearPose.emptyPawed) {
        KeyframeTrack(\.headTurn) {
            LinearKeyframe(-0.25, duration: 0.14, timingCurve: .easeInOut)
            LinearKeyframe(0.25, duration: 0.2, timingCurve: .easeInOut)
            LinearKeyframe(-0.2, duration: 0.18, timingCurve: .easeInOut)
            LinearKeyframe(0.14, duration: 0.16, timingCurve: .easeInOut)
            LinearKeyframe(0, duration: 0.14, timingCurve: .easeInOut)
        }
    }

    /// The head's part of a shrug starting at `start`: shoulders up (head down between them), head tilted,
    /// brows raised, and back.
    @KeyframesBuilder<BearPose>
    private static func shrugHead(after start: TimeInterval) -> some Keyframes<BearPose> {
        KeyframeTrack(\.headLift) {
            LinearKeyframe(0, duration: start)
            SpringKeyframe(0.018, duration: 0.5)
            LinearKeyframe(0.018, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.headTilt) {
            LinearKeyframe(0, duration: start)
            SpringKeyframe(6, duration: 0.5)
            LinearKeyframe(6, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.browLift) {
            LinearKeyframe(0, duration: start)
            SpringKeyframe(-0.02, duration: 0.5)
            LinearKeyframe(-0.02, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
    }

    /// A happy squint and a little head wiggle, while the paws bounce.
    private static let giggle = KeyframeTimeline(initialValue: BearPose()) {
        KeyframeTrack(\.squint) {
            CubicKeyframe(0.012, duration: 0.12)
            LinearKeyframe(0.012, duration: 0.5)
            CubicKeyframe(0, duration: 0.28)
        }
        KeyframeTrack(\.eyeOpenness) {
            CubicKeyframe(0.6, duration: 0.12)
            LinearKeyframe(0.6, duration: 0.5)
            CubicKeyframe(1, duration: 0.28)
        }
        KeyframeTrack(\.headTilt) {
            CubicKeyframe(-4, duration: 0.14)
            CubicKeyframe(4, duration: 0.16)
            CubicKeyframe(-3, duration: 0.16)
            CubicKeyframe(2, duration: 0.16)
            CubicKeyframe(0, duration: 0.14)
        }
        KeyframeTrack(\.handsLift) {
            CubicKeyframe(-0.012, duration: 0.12)
            CubicKeyframe(0, duration: 0.1)
            CubicKeyframe(-0.012, duration: 0.1)
            CubicKeyframe(0, duration: 0.1)
            CubicKeyframe(-0.012, duration: 0.1)
            CubicKeyframe(0, duration: 0.18)
        }
    }
}

#Preview {
    LivelyBear(scene: .people)
        .frame(height: 220)
}
