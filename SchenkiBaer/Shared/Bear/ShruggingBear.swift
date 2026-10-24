import SwiftUI

/// What a search that found nothing shows: the bear looks left and right, then shrugs.
struct SearchWithoutResults: View {
    let searchText: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ContentUnavailableView {
            VStack(spacing: 16) {
                ShruggingBear()
                    // Smaller at very large text sizes, so the text still fits.
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? 90 : 150)
                Text("Keine Treffer für „\(searchText)“")
                    .font(.title2.bold())
            }
        } description: {
            Text("Prüfe die Schreibweise oder versuche es mit einem anderen Wort.")
        }
    }
}

/// The bear looking left and right, then shrugging with its empty paws, and standing still again; after that
/// it only blinks now and then, like the bears on the empty screens. With Reduce Motion it fades in standing
/// still.
struct ShruggingBear: View {
    @State private var start: Date?
    @State private var blinks: [TimeInterval] = []
    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                BearFigure(pose: .emptyPawed)
                    .opacity(isShown ? 1 : 0)
            } else {
                TimelineView(.animation) { context in
                    BearFigure(pose: pose(at: context.date))
                }
            }
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) {
                isShown = true
            }
            start = .now
            blinks = LivelyBear.naturalBlinks(after: Self.shrug.duration)
        }
    }

    private func pose(at date: Date) -> BearPose {
        let time = start.map { date.timeIntervalSince($0) } ?? 0
        var pose = Self.shrug.value(time: min(time, Self.shrug.duration))
        pose.eyeOpenness = min(pose.eyeOpenness, LivelyBear.eyeOpenness(at: time, blinks: blinks))
        return pose
    }

    /// Waits for the keyboard to close, looks left and right, then shrugs: paws up, head down between the
    /// shoulders, brows raised. Holds the shrug a moment and lets it go.
    private static let shrug = KeyframeTimeline(initialValue: BearPose.emptyPawed) {
        KeyframeTrack(\.look) {
            LinearKeyframe(0, duration: 0.4)
            CubicKeyframe(-0.032, duration: 0.25)
            LinearKeyframe(-0.032, duration: 0.35)
            CubicKeyframe(0.032, duration: 0.3)
            LinearKeyframe(0.032, duration: 0.35)
            CubicKeyframe(0, duration: 0.2)
        }
        KeyframeTrack(\.headTilt) {
            LinearKeyframe(0, duration: 0.4)
            CubicKeyframe(-6, duration: 0.25)
            LinearKeyframe(-6, duration: 0.35)
            CubicKeyframe(6, duration: 0.3)
            LinearKeyframe(6, duration: 0.35)
            CubicKeyframe(0, duration: 0.2)
            SpringKeyframe(10, duration: 0.45)
            LinearKeyframe(10, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.headLift) {
            LinearKeyframe(0, duration: 1.85)
            SpringKeyframe(0.015, duration: 0.45)
            LinearKeyframe(0.015, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
        // Empty paws up and out, and back down.
        KeyframeTrack(\.leftPaw) {
            LinearKeyframe(PawPose(), duration: 1.85)
            SpringKeyframe(BearPoseCatalog.shrug.leftPaw, duration: 0.45, spring: .bouncy)
            LinearKeyframe(BearPoseCatalog.shrug.leftPaw, duration: 0.8)
            CubicKeyframe(PawPose(), duration: 0.5)
        }
        KeyframeTrack(\.rightPaw) {
            LinearKeyframe(PawPose(), duration: 1.85)
            SpringKeyframe(BearPoseCatalog.shrug.rightPaw, duration: 0.45, spring: .bouncy)
            LinearKeyframe(BearPoseCatalog.shrug.rightPaw, duration: 0.8)
            CubicKeyframe(PawPose(), duration: 0.5)
        }
        KeyframeTrack(\.browLift) {
            LinearKeyframe(0, duration: 1.85)
            SpringKeyframe(-0.02, duration: 0.45)
            LinearKeyframe(-0.02, duration: 0.8)
            CubicKeyframe(0, duration: 0.5)
        }
    }
}

#Preview {
    SearchWithoutResults(searchText: "Teekanne")
}
