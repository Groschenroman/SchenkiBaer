import SwiftUI

extension View {
    /// Lets the bear peek out from behind the large title when the list is pulled down past its top: pulling
    /// moves the title down, and the space opening above it shows the bear from the ears down. The bear watches
    /// the list's first entry, looking further down the further it moves away. When its present comes into view,
    /// once per pull, it looks at the viewer and holds the present out with a little wiggle: "Look what I've got."
    ///
    /// The finger moves the list, so revealing the bear is no animation. With Reduce Motion the bear also fades
    /// in as the space opens, keeps looking straight ahead, and fades to holding out its present and back.
    ///
    /// Not while `isEnabled` is false: when the screen already shows a bear in front, such as on an empty list.
    func bearPeeksWhenPulledDown(isEnabled: Bool = true) -> some View {
        modifier(PullDownBear(isEnabled: isEnabled))
    }
}

private struct PullDownBear: ViewModifier {
    let isEnabled: Bool
    @State private var pull: CGFloat = 0
    @State private var topInset: CGFloat = 0
    /// When the bear started showing its present; it does so once per pull.
    @State private var showStart: Date?
    @State private var hasShownPresent = false
    /// With Reduce Motion: whether the bear is holding out its present.
    @State private var isHoldingOut = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The bear's height; about half of it is the head.
    private let height: CGFloat = 200
    /// How far above the list's content the large title starts, with the search field showing. The space
    /// opens from there when pulling; it grows with the text size like the title and search field do.
    @ScaledMetric(relativeTo: .largeTitle) private var titleAndSearchHeight: CGFloat = 89

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Pull.self) { geometry in
                Pull(distance: -(geometry.contentOffset.y + geometry.contentInsets.top), topInset: geometry.contentInsets.top)
            } action: { _, new in
                pull = max(0, new.distance)
                topInset = new.topInset
                // Once the list has snapped back, the next pull shows the present again.
                if pull == 0 {
                    hasShownPresent = false
                } else if !hasShownPresent, pull >= Self.presentShows * height {
                    hasShownPresent = true
                    showPresent()
                }
            }
            // Behind the navigation bar's title, in front of the list's background.
            .background(alignment: .top) {
                if isEnabled, pull > 0 {
                    bear
                        .frame(height: height)
                        .frame(maxWidth: .infinity, maxHeight: pull, alignment: .top)
                        .clipped()
                        .opacity(reduceMotion ? min(1, pull / (height * BearFigure.headBottom)) : 1)
                        .padding(.top, topInset - titleAndSearchHeight)
                        .frame(maxHeight: .infinity, alignment: .top)
                        // Measured from the top of the screen, like the list's insets.
                        .ignoresSafeArea(edges: .top)
                        .allowsHitTesting(false)
                }
            }
    }

    @ViewBuilder
    private var bear: some View {
        if reduceMotion {
            ZStack {
                BearFigure()
                BearFigure(pose: Self.show.value(time: 0.8).pose)
                    .opacity(isHoldingOut ? 1 : 0)
            }
        } else {
            TimelineView(.animation(paused: showStart == nil)) { context in
                BearFigure(pose: pose(at: context.date))
            }
        }
    }

    private func showPresent() {
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.3)) { isHoldingOut = true }
            Task {
                try? await Task.sleep(for: .seconds(1.4))
                withAnimation(.easeInOut(duration: 0.3)) { isHoldingOut = false }
            }
        } else {
            showStart = .now
            Task {
                try? await Task.sleep(for: .seconds(Self.show.duration))
                showStart = nil
            }
        }
    }

    /// The bear watching the first entry, blended with showing its present while that plays.
    private func pose(at date: Date) -> BearPose {
        let watching = watchingPose
        guard let showStart else { return watching }
        let frame = Self.show.value(time: date.timeIntervalSince(showStart))
        var pose = frame.pose
        pose.lookDown = watching.lookDown * (1 - frame.weight)
        pose.headPitch = watching.headPitch * (1 - frame.weight)
        return pose
    }

    /// Where the bear looks to watch the middle of the list's first entry. The entry is right below the bear,
    /// so the further the list is pulled, the further down the bear looks; the eyes lead and the head follows.
    private var watchingPose: BearPose {
        let eyes = topInset - titleAndSearchHeight + 0.245 * height
        let entry = topInset + pull + Self.entryMiddle
        // As if the bear looked from a little in front of the screen: the angle down grows quickly at first,
        // then levels off.
        let angle = atan2(max(0, entry - eyes), Self.viewingDistance)
        let down = min(1, max(0, (sin(angle) - 0.45) / 0.5))
        return BearPose(lookDown: down, headPitch: 0.7 * down)
    }

    /// The part of the bear's height that has to be revealed for its present to show.
    private static let presentShows: CGFloat = 0.7
    /// About half a card's height.
    private static let entryMiddle: CGFloat = 40
    private static let viewingDistance: CGFloat = 140

    /// "Look what I've got": looks at the viewer, stretches its arms forward and wiggles the present.
    /// `weight` is how much it has turned from watching the list to looking at the viewer.
    private static let show = KeyframeTimeline(initialValue: Show()) {
        KeyframeTrack(\.weight) {
            CubicKeyframe(1, duration: 0.25)
            LinearKeyframe(1, duration: 1.15)
            CubicKeyframe(0, duration: 0.4)
        }
        KeyframeTrack(\.pose.reach) {
            LinearKeyframe(0, duration: 0.1)
            SpringKeyframe(1, duration: 0.35, spring: .bouncy)
            LinearKeyframe(1, duration: 0.9)
            CubicKeyframe(0, duration: 0.35)
        }
        KeyframeTrack(\.pose.presentTilt) {
            LinearKeyframe(0, duration: 0.5)
            CubicKeyframe(-9, duration: 0.09)
            CubicKeyframe(8, duration: 0.1)
            CubicKeyframe(-7, duration: 0.1)
            CubicKeyframe(6, duration: 0.1)
            CubicKeyframe(-4, duration: 0.09)
            CubicKeyframe(0, duration: 0.09)
        }
        KeyframeTrack(\.pose.squint) {
            CubicKeyframe(0.012, duration: 0.2)
            LinearKeyframe(0.012, duration: 1.0)
            CubicKeyframe(0, duration: 0.3)
        }
        KeyframeTrack(\.pose.eyeOpenness) {
            CubicKeyframe(0.65, duration: 0.2)
            LinearKeyframe(0.65, duration: 1.0)
            CubicKeyframe(1, duration: 0.3)
        }
    }

    nonisolated private struct Show {
        var weight: CGFloat = 0
        var pose = BearPose()
    }

    private struct Pull: Equatable {
        var distance: CGFloat
        var topInset: CGFloat
    }
}
