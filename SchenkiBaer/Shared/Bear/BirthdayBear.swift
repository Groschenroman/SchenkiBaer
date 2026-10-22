import SwiftUI

/// A small bear head wearing a party hat, for people whose birthday is coming up. Every few seconds the hat
/// bobs. With Reduce Motion the hat keeps still.
struct BirthdayBear: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            part(.birthdayBearHead)
            if reduceMotion {
                part(.birthdayBearHat)
            } else {
                part(.birthdayBearHat)
                    .keyframeAnimator(initialValue: 0.0, repeating: true) { hat, angle in
                        // Rocks on its base, which rests between the ears (see BIRTHDAY_VIEWBOX in make_bear.py).
                        hat.rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.51, y: 0.29))
                    } keyframes: { _ in
                        KeyframeTrack {
                            LinearKeyframe(0, duration: 2.6)
                            CubicKeyframe(-14, duration: 0.14)
                            CubicKeyframe(11, duration: 0.18)
                            CubicKeyframe(-6, duration: 0.15)
                            CubicKeyframe(0, duration: 0.13)
                        }
                    }
            }
        }
        .aspectRatio(944 / 1210, contentMode: .fit)
        // Decorative: the card already says when the birthday is.
        .accessibilityHidden(true)
    }

    private func part(_ resource: ImageResource) -> some View {
        Image(resource)
            .resizable()
            .scaledToFit()
    }
}

#Preview {
    BirthdayBear()
        .frame(height: 60)
}
