import SwiftUI

/// The bear on the empty screens: it peeks in from below, breathes and blinks, and giggles when tapped,
/// shaking its present as if guessing what's inside. With Reduce Motion it fades in and keeps still;
/// a tap then fades to its giggling face and back.
struct LivelyBear: View {
    @State private var appearedAt: Date?
    @State private var giggledAt: Date?
    @State private var giggles = 0
    @State private var isGiggling = false
    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                ZStack {
                    BearFigure()
                    BearFigure(pose: Self.giggle.value(time: 0.3))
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
                // The bear rises from below its own frame, as from behind an edge.
                .clipped()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: giggle)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: giggles)
        .onAppear {
            appearedAt = .now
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
        var pose = Self.idle(at: date.timeIntervalSinceReferenceDate)
        if let giggledAt {
            let time = date.timeIntervalSince(giggledAt)
            if time < Self.giggle.duration {
                pose = pose.adding(Self.giggle.value(time: time))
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

    // MARK: - Movements

    /// Breathing, with a blink now and then: every 4.5 seconds, every third time a double blink.
    static func idle(at time: TimeInterval) -> BearPose {
        var pose = BearPose()
        let breath = sin(time * 2 * .pi / 3.6)
        pose.breath = 1 + 0.012 * breath
        // The chest rises with the breath, and carries the head and the present along.
        pose.headLift = -0.0056 * breath
        pose.handsLift = -0.002 * breath
        let cycle = time.truncatingRemainder(dividingBy: 13.5)
        pose.eyeOpenness = [3.0, 7.5, 12.0, 12.32].map { blink(at: cycle - $0) }.min() ?? 1
        return pose
    }

    /// The eyes' openness during a blink that starts at time 0.
    private static func blink(at time: TimeInterval) -> CGFloat {
        let duration = 0.16
        guard time >= 0, time < duration else { return 1 }
        return 1 - sin(time / duration * .pi)
    }

    /// From below the frame up to its place, overshooting a little.
    private static let rise = KeyframeTimeline(initialValue: CGFloat(1)) {
        CubicKeyframe(-0.03, duration: 0.45)
        SpringKeyframe(0, duration: 0.35, spring: .bouncy)
    }

    /// A happy squint and a little head wiggle, while the paws shake the present.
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
        KeyframeTrack(\.presentTilt) {
            LinearKeyframe(0, duration: 0.08)
            CubicKeyframe(-8, duration: 0.09)
            CubicKeyframe(8, duration: 0.1)
            CubicKeyframe(-7, duration: 0.1)
            CubicKeyframe(6, duration: 0.1)
            CubicKeyframe(-4, duration: 0.1)
            CubicKeyframe(0, duration: 0.09)
        }
        KeyframeTrack(\.handsLift) {
            CubicKeyframe(-0.012, duration: 0.12)
            LinearKeyframe(-0.012, duration: 0.5)
            CubicKeyframe(0, duration: 0.28)
        }
    }
}

#Preview {
    LivelyBear()
        .frame(height: 220)
}
