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

/// The bear looking left and right, then shrugging with its empty paws. It keeps the shrug afterwards.
/// With Reduce Motion it fades in already shrugging.
struct ShruggingBear: View {
    @State private var start: Date?
    @State private var isDone = false
    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                BearFigure(pose: Self.shrug.value(time: Self.shrug.duration))
                    .opacity(isShown ? 1 : 0)
            } else {
                TimelineView(.animation(paused: isDone)) { context in
                    let time = isDone ? Self.shrug.duration : start.map { context.date.timeIntervalSince($0) } ?? 0
                    BearFigure(pose: Self.shrug.value(time: min(time, Self.shrug.duration)))
                }
            }
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) {
                isShown = true
            }
            start = .now
        }
        .task {
            // Stops the clock once the shrug is done; the bear keeps shrugging.
            try? await Task.sleep(for: .seconds(Self.shrug.duration))
            isDone = true
        }
    }

    /// Waits for the keyboard to close, looks left and right, then shrugs: paws up, head down between the
    /// shoulders, brows raised.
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
        }
        KeyframeTrack(\.headLift) {
            LinearKeyframe(0, duration: 1.85)
            SpringKeyframe(0.015, duration: 0.45)
        }
        // Empty paws up and out.
        KeyframeTrack(\.leftPaw) {
            LinearKeyframe(PawPose(), duration: 1.85)
            SpringKeyframe(BearPoseCatalog.shrug.leftPaw, duration: 0.45, spring: .bouncy)
        }
        KeyframeTrack(\.rightPaw) {
            LinearKeyframe(PawPose(), duration: 1.85)
            SpringKeyframe(BearPoseCatalog.shrug.rightPaw, duration: 0.45, spring: .bouncy)
        }
        KeyframeTrack(\.browLift) {
            LinearKeyframe(0, duration: 1.85)
            SpringKeyframe(-0.02, duration: 0.45)
        }
    }
}

#Preview {
    SearchWithoutResults(searchText: "Teekanne")
}
