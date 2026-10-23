import SwiftUI

/// How the bear's parts are moved from where they're drawn. Distances are fractions of the bear's height,
/// upwards negative; angles are in degrees. The default pose is the bear as drawn.
nonisolated struct BearPose {
    /// Height of the body, for breathing.
    var breath: CGFloat = 1
    var headLift: CGFloat = 0
    var headTilt: Double = 0
    var browLift: CGFloat = 0
    /// 1 is open, 0 closed.
    var eyeOpenness: CGFloat = 1
    /// Where the eyes look, sideways, as a fraction of the bear's width; right is positive.
    var look: CGFloat = 0
    /// How far the eyes look down, from 0 (straight ahead) to 1 (as far down as they go).
    var lookDown: CGFloat = 0
    /// How far the head tips forward to look down, from 0 to 1.
    var headPitch: CGFloat = 0
    /// How far the cheeks push up into the eyes, for a bigger smile.
    var squint: CGFloat = 0
    /// Moves the present and the paws holding it.
    var handsLift: CGFloat = 0
    var presentTilt: Double = 0
    var presentScale: CGFloat = 1
    /// Moves the present alone, after the paws let go of it.
    var presentFloat: CGFloat = 0
    var presentOpacity: Double = 1
    /// Moves the paws alone.
    var pawsLift: CGFloat = 0
    /// Stretches the arms forward, bringing paws and present toward the viewer, from 0 to 1.
    var reach: CGFloat = 0

    /// This pose with another one's movements added, e.g. a giggle on top of breathing.
    func adding(_ other: BearPose) -> BearPose {
        BearPose(
            breath: breath * other.breath,
            headLift: headLift + other.headLift,
            headTilt: headTilt + other.headTilt,
            browLift: browLift + other.browLift,
            eyeOpenness: eyeOpenness * other.eyeOpenness,
            look: look + other.look,
            lookDown: lookDown + other.lookDown,
            headPitch: headPitch + other.headPitch,
            squint: squint + other.squint,
            handsLift: handsLift + other.handsLift,
            presentTilt: presentTilt + other.presentTilt,
            presentScale: presentScale * other.presentScale,
            presentFloat: presentFloat + other.presentFloat,
            presentOpacity: presentOpacity * other.presentOpacity,
            pawsLift: pawsLift + other.pawsLift,
            reach: reach + other.reach
        )
    }
}

/// The bear holding a present, stacked from its parts so each can move on its own. The parts are drawn by
/// Design/make_bear.py and share one canvas, so they line up when stacked.
struct BearFigure: View {
    var pose = BearPose()

    /// Width over height of the canvas the parts are drawn on.
    static let aspectRatio: CGFloat = 724 / 1090
    /// The bottom of the head, as a fraction of the height: everything above belongs to the head.
    static let headBottom: CGFloat = 0.56

    // Points on the canvas the parts move around (see BEAR_VIEWBOX and BEAR_HEAD in make_bear.py).
    private enum Anchor {
        static let feet = UnitPoint(x: 0.5, y: 0.94)
        static let neck = UnitPoint(x: 0.5, y: 0.56)
        static let eyes = UnitPoint(x: 0.5, y: 0.245)
        static let present = UnitPoint(x: 0.5, y: 0.78)
    }

    var body: some View {
        ZStack {
            part(.bearBody)
                .scaleEffect(x: 1, y: pose.breath, anchor: Anchor.feet)
            ZStack {
                part(.bearHead)
                    // Tipping forward turns the ears away, so they sink a little behind the head's top.
                    .moved(y: 0.006 * pose.headPitch)
                ZStack {
                    part(.bearBrows)
                        .moved(y: pose.browLift + 0.006 * pose.lookDown)
                    // Looking down, the eyes turn down, while the light they reflect stays nearly in place.
                    part(.bearEyes)
                        .scaleEffect(x: 1, y: max(pose.eyeOpenness, 0.05), anchor: Anchor.eyes)
                        .moved(x: pose.look, y: 0.022 * pose.lookDown)
                    part(.bearGlints)
                        .scaleEffect(x: 1, y: max(pose.eyeOpenness, 0.05), anchor: Anchor.eyes)
                        .moved(x: 0.6 * pose.look, y: 0.009 * pose.lookDown)
                    part(.bearCheeks)
                        .moved(y: -pose.squint)
                    part(.bearMuzzle)
                }
                // Tipping forward moves the face down the head.
                .moved(y: 0.018 * pose.headPitch)
            }
            .rotationEffect(.degrees(pose.headTilt), anchor: Anchor.neck)
            .moved(y: pose.headLift)
            part(.bearPresent)
                .scaleEffect(pose.presentScale * (1 + 0.16 * pose.reach), anchor: Anchor.present)
                .rotationEffect(.degrees(pose.presentTilt), anchor: Anchor.present)
                .moved(y: pose.handsLift + pose.presentFloat - 0.03 * pose.reach)
                .opacity(pose.presentOpacity)
            part(.bearPaws)
                .scaleEffect(1 + 0.16 * pose.reach, anchor: Anchor.present)
                .moved(y: pose.handsLift + pose.pawsLift - 0.03 * pose.reach)
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        // Decorative: wherever it appears, text next to it says what's going on.
        .accessibilityHidden(true)
    }

    private func part(_ resource: ImageResource) -> some View {
        Image(resource)
            .resizable()
            .scaledToFit()
    }
}

private extension View {
    /// Moves by fractions of the bear's height (and, sideways, of its width), without changing the layout.
    func moved(x: CGFloat = 0, y: CGFloat = 0) -> some View {
        visualEffect { content, geometry in
            content.offset(x: x * geometry.size.width, y: y * geometry.size.height)
        }
    }
}

#Preview {
    HStack {
        BearFigure()
        BearFigure(pose: BearPose(eyeOpenness: 0.1, squint: 0.01, handsLift: -0.03, presentTilt: -8))
    }
    .frame(height: 220)
}
