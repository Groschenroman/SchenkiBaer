import SwiftUI

/// The bear on the empty screens, with empty paws. It peeks in from below and, once fully in view, plays its
/// screen's little scene; after that it only blinks now and then. It giggles when tapped. Leaving the screen
/// and coming back plays the scene again. With Reduce Motion it fades in and keeps still; a tap then fades to
/// its giggling face and back.
struct LivelyBear: View {
    enum Scene {
        /// No gifts yet: looks at one empty paw, then the other, and shrugs at the viewer.
        case gifts
        /// No people yet: looks out for someone far to the left and to the right, shading its eyes, and shrugs.
        case people
    }

    let scene: Scene
    @State private var appearedAt: Date?
    @State private var blinks: [TimeInterval] = []
    @State private var giggledAt: Date?
    @State private var giggles = 0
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
        .sensoryFeedback(.impact(flexibility: .soft), trigger: giggles)
        .onAppear {
            appearedAt = .now
            blinks = Self.blinkTimes(for: scene)
            withAnimation(.easeIn(duration: 0.4)) {
                isShown = true
            }
        }
    }

    private func giggle() {
        giggles += 1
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
    private static func eyeOpenness(at time: TimeInterval, blinks: [TimeInterval]) -> CGFloat {
        let duration = 0.16
        guard let blink = blinks.last(where: { $0 <= time }), time - blink < duration else { return 1 }
        return 1 - sin((time - blink) / duration * .pi)
    }

    /// The scene's own blinks, then blinks at a natural, random pace: mostly every few seconds, sometimes
    /// after a long stare, sometimes twice in a row.
    private static func blinkTimes(for scene: Scene) -> [TimeInterval] {
        let start = rise.duration
        let scripted: [TimeInterval]
        switch scene {
        case .gifts: scripted = [5.0, 5.3]
        case .people: scripted = [0.2, 5.9, 6.2, 8.8, 9.1]
        }
        var times = scripted.map { start + $0 }
        var time = start + script(for: scene).duration + 1.5
        while time < 3600 {
            times.append(time)
            if Double.random(in: 0..<1) < 0.2 {
                times.append(time + 0.3)
            }
            time += min(1.2 - log(Double.random(in: 0.001..<1)) * 2.8, 10)
        }
        return times.sorted()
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
        }
    }

    /// Looks down at its empty paws, at one, then the other, back up at the viewer, and shrugs.
    private static let giftsScript = KeyframeTimeline(initialValue: BearPose.emptyPawed) {
        KeyframeTrack(\.lookDown) {
            CubicKeyframe(1, duration: 0.5)
            LinearKeyframe(1, duration: 1.7)
            CubicKeyframe(0, duration: 0.4)
        }
        KeyframeTrack(\.headPitch) {
            CubicKeyframe(0.8, duration: 0.6)
            LinearKeyframe(0.8, duration: 1.6)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.look) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(-0.02, duration: 0.25)
            LinearKeyframe(-0.02, duration: 0.55)
            CubicKeyframe(0.02, duration: 0.3)
            LinearKeyframe(0.02, duration: 0.5)
            CubicKeyframe(0, duration: 0.3)
        }
        KeyframeTrack(\.headTurn) {
            LinearKeyframe(0, duration: 0.65)
            CubicKeyframe(-0.35, duration: 0.35)
            LinearKeyframe(-0.35, duration: 0.4)
            CubicKeyframe(0.35, duration: 0.45)
            LinearKeyframe(0.35, duration: 0.35)
            CubicKeyframe(0, duration: 0.4)
        }
        // Each paw lifts and turns a little while the bear looks at it.
        KeyframeTrack(\.leftPaw.dy) {
            LinearKeyframe(0, duration: 0.6)
            SpringKeyframe(-30, duration: 0.3)
            LinearKeyframe(-30, duration: 0.5)
            SpringKeyframe(0, duration: 0.3)
            LinearKeyframe(0, duration: 1.2)
            SpringKeyframe(-190, duration: 0.5, spring: .bouncy)
            LinearKeyframe(-190, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.rightPaw.dy) {
            LinearKeyframe(0, duration: 1.4)
            SpringKeyframe(-30, duration: 0.3)
            LinearKeyframe(-30, duration: 0.5)
            SpringKeyframe(0, duration: 0.3)
            LinearKeyframe(0, duration: 0.4)
            SpringKeyframe(-190, duration: 0.5, spring: .bouncy)
            LinearKeyframe(-190, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.leftPaw.angle) {
            LinearKeyframe(0, duration: 0.6)
            SpringKeyframe(-10, duration: 0.3)
            LinearKeyframe(-10, duration: 0.5)
            SpringKeyframe(0, duration: 0.3)
            LinearKeyframe(0, duration: 1.2)
            SpringKeyframe(-45, duration: 0.5)
            LinearKeyframe(-45, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.rightPaw.angle) {
            LinearKeyframe(0, duration: 1.4)
            SpringKeyframe(10, duration: 0.3)
            LinearKeyframe(10, duration: 0.5)
            SpringKeyframe(0, duration: 0.3)
            LinearKeyframe(0, duration: 0.4)
            SpringKeyframe(45, duration: 0.5)
            LinearKeyframe(45, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        // The shrug: paws out, shoulders up, head tilted, brows raised.
        KeyframeTrack(\.leftPaw.dx) {
            LinearKeyframe(0, duration: 2.9)
            SpringKeyframe(-85, duration: 0.5, spring: .bouncy)
            LinearKeyframe(-85, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.rightPaw.dx) {
            LinearKeyframe(0, duration: 2.9)
            SpringKeyframe(85, duration: 0.5, spring: .bouncy)
            LinearKeyframe(85, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        Self.shrugHead(after: 2.9)
    }

    /// Blinks, looks out for someone far to the left, shading its eyes with its paw, then to the right, back at
    /// the viewer, blinks twice and shrugs.
    private static let peopleScript = KeyframeTimeline(initialValue: BearPose.emptyPawed) {
        KeyframeTrack(\.headTurn) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(-1, duration: 0.6)
            LinearKeyframe(-1, duration: 1.4)
            CubicKeyframe(1, duration: 0.9)
            LinearKeyframe(1, duration: 1.4)
            CubicKeyframe(0, duration: 0.7)
        }
        KeyframeTrack(\.look) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(-0.03, duration: 0.5)
            LinearKeyframe(-0.03, duration: 1.5)
            CubicKeyframe(0.03, duration: 0.8)
            LinearKeyframe(0.03, duration: 1.5)
            CubicKeyframe(0, duration: 0.6)
        }
        KeyframeTrack(\.squint) {
            LinearKeyframe(0, duration: 1.0)
            CubicKeyframe(0.006, duration: 0.3)
            LinearKeyframe(0.006, duration: 3.6)
            CubicKeyframe(0, duration: 0.3)
        }
        // The left paw goes up around the outside of the head to the brow, and back down the same way.
        KeyframeTrack(\.leftPaw.dx) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(-80, duration: 0.35)
            CubicKeyframe(70, duration: 0.35)
            LinearKeyframe(70, duration: 1.3)
            CubicKeyframe(-80, duration: 0.3)
            CubicKeyframe(0, duration: 0.35)
            // The shrug.
            LinearKeyframe(0, duration: 3.3)
            SpringKeyframe(-85, duration: 0.5, spring: .bouncy)
            LinearKeyframe(-85, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.leftPaw.dy) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(-420, duration: 0.35)
            CubicKeyframe(-664, duration: 0.35)
            LinearKeyframe(-664, duration: 1.3)
            CubicKeyframe(-420, duration: 0.3)
            CubicKeyframe(0, duration: 0.35)
            // The shrug.
            LinearKeyframe(0, duration: 3.3)
            SpringKeyframe(-190, duration: 0.5, spring: .bouncy)
            LinearKeyframe(-190, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.leftPaw.angle) {
            LinearKeyframe(0, duration: 0.6)
            CubicKeyframe(40, duration: 0.35)
            CubicKeyframe(80, duration: 0.35)
            LinearKeyframe(80, duration: 1.3)
            CubicKeyframe(40, duration: 0.3)
            CubicKeyframe(0, duration: 0.35)
            // The shrug.
            LinearKeyframe(0, duration: 3.3)
            SpringKeyframe(-45, duration: 0.5)
            LinearKeyframe(-45, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        // Then the right paw, mirrored.
        KeyframeTrack(\.rightPaw.dx) {
            LinearKeyframe(0, duration: 2.9)
            CubicKeyframe(80, duration: 0.35)
            CubicKeyframe(-70, duration: 0.35)
            LinearKeyframe(-70, duration: 1.3)
            CubicKeyframe(80, duration: 0.3)
            CubicKeyframe(0, duration: 0.35)
            // The shrug.
            LinearKeyframe(0, duration: 1.0)
            SpringKeyframe(85, duration: 0.5, spring: .bouncy)
            LinearKeyframe(85, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.rightPaw.dy) {
            LinearKeyframe(0, duration: 2.9)
            CubicKeyframe(-420, duration: 0.35)
            CubicKeyframe(-664, duration: 0.35)
            LinearKeyframe(-664, duration: 1.3)
            CubicKeyframe(-420, duration: 0.3)
            CubicKeyframe(0, duration: 0.35)
            LinearKeyframe(0, duration: 1.0)
            SpringKeyframe(-190, duration: 0.5, spring: .bouncy)
            LinearKeyframe(-190, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.rightPaw.angle) {
            LinearKeyframe(0, duration: 2.9)
            CubicKeyframe(-40, duration: 0.35)
            CubicKeyframe(-80, duration: 0.35)
            LinearKeyframe(-80, duration: 1.3)
            CubicKeyframe(-40, duration: 0.3)
            CubicKeyframe(0, duration: 0.35)
            LinearKeyframe(0, duration: 1.0)
            SpringKeyframe(45, duration: 0.5)
            LinearKeyframe(45, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        Self.shrugHead(after: 6.6)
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
