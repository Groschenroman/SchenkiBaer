import SwiftUI

extension View {
    /// Lets the bear peek out from behind the large title when the list is pulled down past its top: pulling
    /// moves the title down, and the space opening above it shows the bear from the ears down. The finger
    /// moves the list, so this is no animation; with Reduce Motion the bear also fades in as the space opens.
    func bearPeeksWhenPulledDown() -> some View {
        modifier(PullDownBear())
    }
}

private struct PullDownBear: ViewModifier {
    @State private var pull: CGFloat = 0
    @State private var topInset: CGFloat = 0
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
            }
            // Behind the navigation bar's title, in front of the list's background.
            .background(alignment: .top) {
                if pull > 0 {
                    BearFigure()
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

    private struct Pull: Equatable {
        var distance: CGFloat
        var topInset: CGFloat
    }
}
