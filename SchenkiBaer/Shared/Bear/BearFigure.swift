import SwiftUI

/// Where one paw is, moved from where it's drawn (resting on the belly, or gripping the present's side).
/// Distances are in the units of the bear's canvas (724 wide, 1090 high), upwards negative; the angle is in
/// degrees, clockwise.
nonisolated struct PawPose {
    var dx: CGFloat = 0
    var dy: CGFloat = 0
    var angle: Double = 0
    /// 1 is open, smaller curls it into a fist.
    var size: CGFloat = 1
    /// Bends the elbow further outward (or, negative, inward), in canvas units, e.g. for fists on the hips.
    var elbowOut: CGFloat = 0

    func adding(_ other: PawPose) -> PawPose {
        PawPose(dx: dx + other.dx, dy: dy + other.dy, angle: angle + other.angle, size: size * other.size,
                elbowOut: elbowOut + other.elbowOut)
    }
}

/// So a whole paw position can be a keyframe.
nonisolated extension PawPose: Animatable {
    var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<Double, AnimatablePair<CGFloat, CGFloat>>> {
        get { AnimatablePair(AnimatablePair(dx, dy), AnimatablePair(angle, AnimatablePair(size, elbowOut))) }
        set {
            dx = newValue.first.first
            dy = newValue.first.second
            angle = newValue.second.first
            size = newValue.second.second.first
            elbowOut = newValue.second.second.second
        }
    }
}

/// How the bear's parts are moved from where they're drawn. Distances are fractions of the bear's height,
/// upwards negative; angles are in degrees. The default pose is the bear as drawn.
nonisolated struct BearPose {
    /// Height of the body, for breathing.
    var breath: CGFloat = 1
    var headLift: CGFloat = 0
    var headTilt: Double = 0
    /// Turns the head sideways, from -1 (in profile, facing the left edge of the screen) to 1 (facing the right).
    var headTurn: CGFloat = 0
    var browLift: CGFloat = 0
    /// Raises one brow on its own, on top of `browLift`; upwards negative, like `browLift`.
    var browLeftLift: CGFloat = 0
    var browRightLift: CGFloat = 0
    /// Twists the mouth to one side, as when pondering, from -1 to 1.
    var mouthTwist: CGFloat = 0
    /// 1 is open, 0 closed.
    var eyeOpenness: CGFloat = 1
    /// Closes the eye on the left of the screen alone, from 0 (open) to 1 (shut in a wink).
    var wink: CGFloat = 0
    /// Where the eyes look, sideways, as a fraction of the bear's width; right is positive.
    var look: CGFloat = 0
    /// How far the eyes look down, from 0 (straight ahead) to 1 (as far down as they go); negative looks up.
    var lookDown: CGFloat = 0
    /// How far the head tips forward to look down, from 0 to 1.
    var headPitch: CGFloat = 0
    /// How far the cheeks push up into the eyes, for a bigger smile.
    var squint: CGFloat = 0
    /// Pink, manga-style blushing on the cheeks, from 0 to 1.
    var blush: CGFloat = 0
    /// Drops of sweat running down the forehead: `sweat` is how far they've run (0 to 1), `sweatOpacity`
    /// how visible they are.
    var sweat: CGFloat = 0
    var sweatOpacity: CGFloat = 0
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
    /// Each paw on its own; "left" is the one on the left of the screen.
    var leftPaw = PawPose()
    var rightPaw = PawPose()
    /// A hammer in the right paw, from 0 (none) to 1. It turns with the paw, held firmly.
    var hammerOpacity: CGFloat = 0
    /// Rocks the whole bear from its feet, in degrees.
    var bodyWiggle: Double = 0
    /// The tip of the tongue poking up out of the corner of the mouth, as when concentrating, from 0 to 1.
    var tongue: CGFloat = 0
    /// A sheet of paper, nearly folded into a paper hat, held in both paws at the belly, from 0 (none) to 1.
    var paperHatOpacity: CGFloat = 0
    /// Turns the paws round, showing their palms with the pads instead of their backs, from 0 to 1.
    var palms: CGFloat = 0
    /// Eyes shut in delight, drawn as two arches curving up, like "^ ^", from 0 (open eyes) to 1.
    var happyEyes: CGFloat = 0

    /// The bear without its present, paws resting on its belly.
    static let emptyPawed = BearPose(presentOpacity: 0)

    /// This pose with another one's movements added, e.g. a giggle on top of breathing.
    func adding(_ other: BearPose) -> BearPose {
        BearPose(
            breath: breath * other.breath,
            headLift: headLift + other.headLift,
            headTilt: headTilt + other.headTilt,
            headTurn: headTurn + other.headTurn,
            browLift: browLift + other.browLift,
            browLeftLift: browLeftLift + other.browLeftLift,
            browRightLift: browRightLift + other.browRightLift,
            mouthTwist: mouthTwist + other.mouthTwist,
            eyeOpenness: eyeOpenness * other.eyeOpenness,
            wink: wink + other.wink,
            look: look + other.look,
            lookDown: lookDown + other.lookDown,
            headPitch: headPitch + other.headPitch,
            squint: squint + other.squint,
            blush: blush + other.blush,
            sweat: sweat + other.sweat,
            sweatOpacity: sweatOpacity + other.sweatOpacity,
            handsLift: handsLift + other.handsLift,
            presentTilt: presentTilt + other.presentTilt,
            presentScale: presentScale * other.presentScale,
            presentFloat: presentFloat + other.presentFloat,
            presentOpacity: presentOpacity * other.presentOpacity,
            pawsLift: pawsLift + other.pawsLift,
            reach: reach + other.reach,
            leftPaw: leftPaw.adding(other.leftPaw),
            rightPaw: rightPaw.adding(other.rightPaw),
            hammerOpacity: hammerOpacity + other.hammerOpacity,
            bodyWiggle: bodyWiggle + other.bodyWiggle,
            tongue: tongue + other.tongue,
            paperHatOpacity: paperHatOpacity + other.paperHatOpacity,
            palms: palms + other.palms,
            happyEyes: happyEyes + other.happyEyes
        )
    }
}

/// The bear, stacked from its parts so each can move on its own. The parts are drawn by Design/make_bear.py
/// and share one canvas, so they line up when stacked; arms, hammer, sweat and blush are drawn here.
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
            BearHead(pose: pose)
                .rotationEffect(.degrees(pose.headTilt), anchor: Anchor.neck)
                .moved(y: pose.headLift)
            // In front of head and body, as arms raised toward the viewer are.
            BearArms(pose: pose)
            // The paws tilt with the present they hold, so wiggling it moves them too.
            ZStack {
                part(.bearPresent)
                    .scaleEffect(pose.presentScale * (1 + 0.16 * pose.reach), anchor: Anchor.present)
                    .moved(y: pose.handsLift + pose.presentFloat - 0.03 * pose.reach)
                    .opacity(pose.presentOpacity)
                if pose.paperHatOpacity > 0 {
                    PaperHat()
                        .moved(y: pose.handsLift)
                        .opacity(pose.paperHatOpacity)
                }
                BearPaw(side: .left, pose: pose)
                BearPaw(side: .right, pose: pose)
            }
            .rotationEffect(.degrees(pose.presentTilt), anchor: Anchor.present)
        }
        .rotationEffect(.degrees(pose.bodyWiggle), anchor: Anchor.feet)
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        // Moves as one when the screen around it animates, as when the keyboard pushes it up. Without it, the
        // parts that place themselves from their own geometry would arrive late, and the bear fall apart.
        .geometryGroup()
        // Decorative: wherever it appears, text next to it says what's going on.
        .accessibilityHidden(true)
    }
}

/// Converts between the bear's drawing canvas (see BEAR_VIEWBOX in make_bear.py) and a view of any size.
nonisolated enum BearCanvas {
    static let origin = CGPoint(x: 150, y: 40)
    static let size = CGSize(width: 724, height: 1090)

    static func point(_ x: CGFloat, _ y: CGFloat, in viewSize: CGSize) -> CGPoint {
        CGPoint(x: (x - origin.x) / size.width * viewSize.width, y: (y - origin.y) / size.height * viewSize.height)
    }

    static func unitPoint(_ x: CGFloat, _ y: CGFloat) -> UnitPoint {
        UnitPoint(x: (x - origin.x) / size.width, y: (y - origin.y) / size.height)
    }

    /// A point of the head's own 1024 box (see BEAR_HEAD), on the canvas.
    static func head(_ x: CGFloat, _ y: CGFloat) -> (CGFloat, CGFloat) {
        (512 + (x - 512) * 0.62, 40 + y * 0.62)
    }
}

/// The head. Turning it sideways is drawn as a pseudo-3D turn in 2D: the face's features slide toward the
/// side it turns to and narrow, the snout moves out to the edge of the head, the eye turning away fades out,
/// and the ears slide toward the back of the head.
private struct BearHead: View {
    let pose: BearPose

    var body: some View {
        let turn = min(1, max(-1, pose.headTurn))
        let sideways = abs(turn)
        // The eye on the side the head turns toward goes around the side of the head; it fades out in profile.
        let farEyeOpacity = Double(1 - min(1, max(0, (sideways - 0.55) / 0.35)))
        // How far nose and mouth have changed from their front shapes toward their profile ones.
        let profile = min(1, sideways / 0.9)
        ZStack {
            // The ears slide toward the back of the head.
            part(.bearEars)
                .scaleEffect(x: 1 - 0.3 * sideways, anchor: .center)
                // Tipping forward turns the ears away, so they sink a little behind the head's top.
                .moved(x: -0.06 * turn, y: 0.006 * pose.headPitch)
            part(.bearHead)
                .scaleEffect(x: 1 - 0.1 * sideways, anchor: .center)
                .moved(x: -0.02 * turn)
            ZStack {
                part(.bearBrowLeft)
                    .moved(y: pose.browLift + pose.browLeftLift + 0.006 * pose.lookDown)
                    .opacity(turn < 0 ? farEyeOpacity : 1)
                part(.bearBrowRight)
                    .moved(y: pose.browLift + pose.browRightLift + 0.006 * pose.lookDown)
                    .opacity(turn > 0 ? farEyeOpacity : 1)
                // Looking down, the eyes turn down, while the light they reflect stays nearly in place.
                // Shut in delight, the eyes give way to arches (drawn in FaceDecorations).
                let openEyes = Double(1 - min(1, pose.happyEyes))
                eye(.bearEyeLeft, glints: .bearGlintsLeft, openness: pose.eyeOpenness * (1 - min(1, pose.wink)))
                    .opacity((turn < 0 ? farEyeOpacity : 1) * openEyes)
                eye(.bearEyeRight, glints: .bearGlintsRight, openness: pose.eyeOpenness)
                    .opacity((turn > 0 ? farEyeOpacity : 1) * openEyes)
                part(.bearCheeks)
                    .moved(y: -pose.squint)
                FaceDecorations(pose: pose)
            }
            .scaleEffect(x: 1 - 0.25 * sideways, anchor: .center)
            .moved(x: 0.2 * turn, y: 0.018 * pose.headPitch)
            // The snout sticks out furthest: in profile it reaches past the head's outline.
            ZStack {
                part(.bearMuzzle)
                // Nose and mouth change shape as the head turns, from the front ones to the profile ones.
                SnoutNose(profile: profile, facingRight: turn >= 0)
                // The tongue behind the mouth's line, so it seems to come out of it.
                if pose.tongue > 0 {
                    Tongue()
                        .scaleEffect(1.25 * pose.tongue, anchor: Self.mouthCorner)
                }
                SnoutMouth(profile: profile, facingRight: turn >= 0)
                    .scaleEffect(x: 1 - 0.25 * abs(pose.mouthTwist), anchor: Self.mouth)
                    .rotationEffect(.degrees(22 * pose.mouthTwist), anchor: Self.mouth)
                    .moved(x: 0.03 * pose.mouthTwist, y: -0.004 * abs(pose.mouthTwist))
            }
            .scaleEffect(x: 1 - 0.3 * sideways, anchor: .center)
            // Tipping forward moves the face down the head.
            .moved(x: 0.3 * turn, y: 0.018 * pose.headPitch)
        }
    }

    /// The middle of the mouth, which it twists around.
    private static let mouth = BearCanvas.unitPoint(512, 437)
    /// The right corner of the mouth (566, 622 in the head's box), where the tongue comes out.
    private static let mouthCorner: UnitPoint = {
        let (x, y) = BearCanvas.head(552, 640)
        return BearCanvas.unitPoint(x, y)
    }()

    private func eye(_ resource: ImageResource, glints: ImageResource, openness: CGFloat) -> some View {
        let anchor = UnitPoint(x: 0.5, y: 0.245)
        return ZStack {
            part(resource)
                .scaleEffect(x: 1, y: max(openness, 0.05), anchor: anchor)
                .moved(x: pose.look, y: 0.022 * pose.lookDown)
            part(glints)
                .scaleEffect(x: 1, y: max(openness, 0.05), anchor: anchor)
                .moved(x: 0.6 * pose.look, y: 0.009 * pose.lookDown)
        }
    }
}

/// The nose, from the front a rounded shape, in profile a triangle at the snout's outer edge. In between, its
/// outline changes point by point, so it stays one nose throughout the turn. Drawn in the head's own 1024 box
/// (see BEAR_HEAD in make_bear.py; the front shape is the one drawn there).
private struct SnoutNose: View {
    /// 0 is the front nose, 1 the profile one.
    let profile: CGFloat
    let facingRight: Bool

    private static let samples = 14

    var body: some View {
        Canvas { context, size in
            let outline = Self.outline(profile: profile, facingRight: facingRight)
            var path = Path()
            path.addLines(outline.map { SnoutGeometry.point($0, in: size) })
            path.closeSubpath()
            let nose = Color(red: 0x2A / 255, green: 0x21 / 255, blue: 0x1D / 255)
            let scale = SnoutGeometry.scale(in: size)
            context.fill(path, with: .color(nose))
            context.stroke(path, with: .color(nose), style: StrokeStyle(lineWidth: 6 * scale, lineJoin: .round))
            // The shine moves and shrinks with the nose.
            let center = SnoutGeometry.mix(CGPoint(x: 488, y: 510), SnoutGeometry.side(CGPoint(x: 630, y: 506), facingRight), profile)
            let width = (60 + (28 - 60) * profile) * scale, height = (22 + (12 - 22) * profile) * scale
            let shine = SnoutGeometry.point(center, in: size)
            context.fill(Path(ellipseIn: CGRect(x: shine.x - width / 2, y: shine.y - height / 2, width: width, height: height)),
                         with: .color(Color(red: 0x4F / 255, green: 0x43 / 255, blue: 0x3E / 255)))
        }
        .allowsHitTesting(false)
    }

    /// The front outline's three curves (top, right side down to the tip, tip back to the left) each match one
    /// side of the profile triangle (top, front edge, back), so the outline keeps its order while it changes.
    private static func outline(profile: CGFloat, facingRight: Bool) -> [CGPoint] {
        let front: [[CGPoint]] = [
            [CGPoint(x: 436, y: 522), CGPoint(x: 436, y: 486), CGPoint(x: 588, y: 486), CGPoint(x: 588, y: 522)],
            [CGPoint(x: 588, y: 522), CGPoint(x: 588, y: 562), CGPoint(x: 548, y: 594), CGPoint(x: 512, y: 598)],
            [CGPoint(x: 512, y: 598), CGPoint(x: 476, y: 594), CGPoint(x: 436, y: 562), CGPoint(x: 436, y: 522)],
        ]
        let corners = [CGPoint(x: 584, y: 486), CGPoint(x: 674, y: 488), CGPoint(x: 688, y: 592)]
        var points: [CGPoint] = []
        for segment in 0..<3 {
            let start = SnoutGeometry.side(corners[segment], facingRight)
            let end = SnoutGeometry.side(corners[(segment + 1) % 3], facingRight)
            for step in 0..<samples {
                let t = CGFloat(step) / CGFloat(samples)
                let curve = front[segment]
                // Mirrored with the triangle when facing left, so both outlines run the same way round and the
                // nose doesn't fold over itself halfway.
                let a = SnoutGeometry.side(SnoutGeometry.cubic(curve[0], curve[1], curve[2], curve[3], t), facingRight)
                points.append(SnoutGeometry.mix(a, SnoutGeometry.mix(start, end, t), profile))
            }
        }
        return points
    }
}

/// The mouth, from the front a smiling U, in profile half of one at the snout's outer edge; in between it
/// changes point by point. Drawn like `SnoutNose`.
private struct SnoutMouth: View {
    let profile: CGFloat
    let facingRight: Bool

    private static let samples = 18

    var body: some View {
        Canvas { context, size in
            var path = Path()
            for step in 0...Self.samples {
                let t = CGFloat(step) / CGFloat(Self.samples)
                // From the end of the U on the side the bear faces toward the other end.
                let a = SnoutGeometry.cubic(CGPoint(x: 566, y: 622), CGPoint(x: 548, y: 668), CGPoint(x: 476, y: 668), CGPoint(x: 458, y: 622), t)
                let b = SnoutGeometry.quad(CGPoint(x: 688, y: 622), CGPoint(x: 678, y: 684), CGPoint(x: 604, y: 664), t)
                let front = facingRight ? a : CGPoint(x: 1024 - a.x, y: a.y)
                let point = SnoutGeometry.point(SnoutGeometry.mix(front, SnoutGeometry.side(b, facingRight), profile), in: size)
                step == 0 ? path.move(to: point) : path.addLine(to: point)
            }
            context.stroke(path, with: .color(Color(red: 0x2A / 255, green: 0x21 / 255, blue: 0x1D / 255)),
                           style: StrokeStyle(lineWidth: 12 * SnoutGeometry.scale(in: size), lineCap: .round, lineJoin: .round))
        }
        .allowsHitTesting(false)
    }
}

nonisolated private enum SnoutGeometry {
    /// A point of the head's 1024 box, in a view the size of the bear's canvas.
    static func point(_ p: CGPoint, in size: CGSize) -> CGPoint {
        let (x, y) = BearCanvas.head(p.x, p.y)
        return BearCanvas.point(x, y, in: size)
    }

    /// How many view points one unit of the head's box is.
    static func scale(in size: CGSize) -> CGFloat {
        size.width / BearCanvas.size.width * 0.62
    }

    /// A profile point for the side the bear faces; the shapes are drawn facing right.
    static func side(_ p: CGPoint, _ facingRight: Bool) -> CGPoint {
        facingRight ? p : CGPoint(x: 1024 - p.x, y: p.y)
    }

    static func mix(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    static func cubic(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, _ t: CGFloat) -> CGPoint {
        let u = 1 - t
        return CGPoint(x: u * u * u * p0.x + 3 * u * u * t * p1.x + 3 * u * t * t * p2.x + t * t * t * p3.x,
                       y: u * u * u * p0.y + 3 * u * u * t * p1.y + 3 * u * t * t * p2.y + t * t * t * p3.y)
    }

    static func quad(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ t: CGFloat) -> CGPoint {
        let u = 1 - t
        return CGPoint(x: u * u * p0.x + 2 * u * t * p1.x + t * t * p2.x, y: u * u * p0.y + 2 * u * t * p1.y + t * t * p2.y)
    }
}

/// The tip of the tongue, poking up and out of the right corner of the mouth: concentrating hard. Drawn in the
/// head's 1024 box (see BEAR_HEAD in make_bear.py).
private struct Tongue: View {
    var body: some View {
        Canvas { context, size in
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                let (cx, cy) = BearCanvas.head(x, y)
                return BearCanvas.point(cx, cy, in: size)
            }
            let scale = size.width / BearCanvas.size.width * 0.62
            var tongue = Path()
            tongue.move(to: point(530, 654))
            tongue.addCurve(to: point(586, 596), control1: point(526, 626), control2: point(552, 594))
            tongue.addCurve(to: point(600, 640), control1: point(612, 598), control2: point(616, 622))
            tongue.addCurve(to: point(530, 654), control1: point(586, 656), control2: point(556, 666))
            tongue.closeSubpath()
            context.fill(tongue, with: .color(Color(red: 0xE8 / 255, green: 0x7A / 255, blue: 0x8E / 255)))
            context.stroke(tongue, with: .color(Color(red: 0x2A / 255, green: 0x21 / 255, blue: 0x1D / 255)),
                           style: StrokeStyle(lineWidth: 10 * scale, lineJoin: .round))
            // The groove down its middle.
            var groove = Path()
            groove.move(to: point(560, 640))
            groove.addQuadCurve(to: point(586, 612), control: point(568, 620))
            context.stroke(groove, with: .color(Color(red: 0xC2 / 255, green: 0x4E / 255, blue: 0x66 / 255)),
                           style: StrokeStyle(lineWidth: 7 * scale, lineCap: .round))
        }
        .allowsHitTesting(false)
    }
}

/// A sheet of paper, nearly folded into a paper hat: the peaked front with its printed lines and the brim's
/// left half folded up, its right half still hanging down unfolded. Held in both paws at the belly; drawn on
/// the bear's canvas, behind the paws, which hold its ends.
private struct PaperHat: View {
    var body: some View {
        Canvas { context, size in
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { BearCanvas.point(x, y, in: size) }
            let unit = size.width / BearCanvas.size.width
            let paper = Color(red: 0xFB / 255, green: 0xF7 / 255, blue: 0xEF / 255)
            let shade = Color(red: 0xE4 / 255, green: 0xDA / 255, blue: 0xC8 / 255)
            let crease = Color(red: 0xB9 / 255, green: 0xAD / 255, blue: 0x9C / 255)
            let edge = Color(red: 0x8A / 255, green: 0x7E / 255, blue: 0x70 / 255)
            func polygon(_ points: [(CGFloat, CGFloat)]) -> Path {
                var path = Path()
                path.addLines(points.map { point($0.0, $0.1) })
                path.closeSubpath()
                return path
            }
            // The back half, peeking out beside the front one's peak.
            let back = polygon([(318, 872), (520, 628), (714, 872)])
            // The front: a tall triangle up to the peak.
            let front = polygon([(300, 884), (500, 636), (708, 884)])
            // The brim folded up along the bottom, its left half done...
            let brim = polygon([(290, 830), (516, 830), (516, 906), (298, 906)])
            // ...its right half still hanging down flat, not yet folded up.
            let flap = polygon([(516, 900), (690, 900), (672, 986), (528, 976)])
            let style = StrokeStyle(lineWidth: 5 * unit, lineJoin: .round)
            context.fill(back, with: .color(shade))
            context.stroke(back, with: .color(edge), style: style)
            context.fill(front, with: .color(paper))
            context.stroke(front, with: .color(edge), style: style)
            // Printed lines, as on a page of a newspaper, and the fold down the middle.
            var print = Path()
            for (y, half) in [(716.0, 40.0), (748, 66), (780, 92), (812, 118)] {
                print.move(to: point(500 - half, y))
                print.addLine(to: point(500 - 8, y))
                print.move(to: point(500 + 8, y))
                print.addLine(to: point(500 + half, y))
            }
            context.stroke(print, with: .color(crease.opacity(0.7)), style: StrokeStyle(lineWidth: 7 * unit, lineCap: .round))
            var fold = Path()
            fold.move(to: point(500, 652))
            fold.addLine(to: point(500, 828))
            context.stroke(fold, with: .color(crease), style: StrokeStyle(lineWidth: 4 * unit, lineCap: .round))
            context.fill(flap, with: .color(shade))
            context.stroke(flap, with: .color(edge), style: style)
            context.fill(brim, with: .color(paper))
            context.stroke(brim, with: .color(edge), style: style)
            var brimFold = Path()
            brimFold.move(to: point(298, 846))
            brimFold.addLine(to: point(512, 846))
            context.stroke(brimFold, with: .color(crease), style: StrokeStyle(lineWidth: 4 * unit, lineCap: .round))
        }
        .allowsHitTesting(false)
    }
}

/// Blushing cheeks and drops of sweat, on the face.
private struct FaceDecorations: View {
    let pose: BearPose

    var body: some View {
        Canvas { context, size in
            if pose.happyEyes > 0 {
                var arches = context
                arches.opacity = Double(min(1, pose.happyEyes))
                // Over each eye (centers 366 and 658, 424 in the head's box), as wide as it, curving up.
                var path = Path()
                for x in [366.0, 658.0] {
                    let (startX, startY) = BearCanvas.head(x - 46, 440)
                    let (topX, topY) = BearCanvas.head(x, 376)
                    let (endX, endY) = BearCanvas.head(x + 46, 440)
                    path.move(to: BearCanvas.point(startX, startY, in: size))
                    path.addQuadCurve(to: BearCanvas.point(endX, endY, in: size), control: BearCanvas.point(topX, topY, in: size))
                }
                arches.stroke(path, with: .color(Color(red: 0x21 / 255, green: 0x1A / 255, blue: 0x16 / 255)),
                              style: StrokeStyle(lineWidth: 18 * 0.62 / BearCanvas.size.width * size.width, lineCap: .round))
            }
            if pose.blush > 0 {
                var blushing = context
                blushing.opacity = Double(min(1, pose.blush))
                for x in [300.0, 724.0] {
                    let (cx, cy) = BearCanvas.head(x, 575)
                    let center = BearCanvas.point(cx, cy, in: size)
                    let radius = 52 / BearCanvas.size.width * size.width
                    let cheek = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius * 0.55, width: radius * 2, height: radius * 1.1))
                    blushing.fill(cheek, with: .radialGradient(
                        Gradient(colors: [Color(red: 1, green: 0.45, blue: 0.6).opacity(0.9), Color(red: 1, green: 0.45, blue: 0.6).opacity(0)]),
                        center: center, startRadius: 0, endRadius: radius))
                    // Manga-style hatching across the blush.
                    var lines = Path()
                    for offset in [-0.45, 0, 0.45] {
                        let x0 = center.x + offset * radius
                        lines.move(to: CGPoint(x: x0 - radius * 0.12, y: center.y + radius * 0.25))
                        lines.addLine(to: CGPoint(x: x0 + radius * 0.12, y: center.y - radius * 0.25))
                    }
                    blushing.stroke(lines, with: .color(Color(red: 0.9, green: 0.3, blue: 0.45).opacity(0.8)),
                                    style: StrokeStyle(lineWidth: max(1, radius * 0.07), lineCap: .round))
                }
            }
            if pose.sweatOpacity > 0 {
                var sweating = context
                sweating.opacity = Double(min(1, pose.sweatOpacity))
                // Three drops on the forehead, starting one after another.
                for (index, (x, y)) in [(640.0, 230.0), (700.0, 290.0), (585.0, 270.0)].enumerated() {
                    let progress = min(1, max(0, pose.sweat * 1.4 - CGFloat(index) * 0.2))
                    let (cx, cy) = BearCanvas.head(x, y + progress * 120)
                    let center = BearCanvas.point(cx, cy, in: size)
                    let width = 22 / BearCanvas.size.width * size.width
                    sweating.fill(Self.drop(at: center, width: width), with: .color(Color(red: 0.55, green: 0.8, blue: 0.97)))
                    sweating.fill(Path(ellipseIn: CGRect(x: center.x - width * 0.18, y: center.y + width * 0.1, width: width * 0.22, height: width * 0.32)),
                                  with: .color(.white.opacity(0.8)))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private static func drop(at center: CGPoint, width: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: center.x, y: center.y - width * 0.9))
        path.addCurve(to: CGPoint(x: center.x, y: center.y + width * 0.55),
                      control1: CGPoint(x: center.x + width * 0.75, y: center.y),
                      control2: CGPoint(x: center.x + width * 0.55, y: center.y + width * 0.55))
        path.addCurve(to: CGPoint(x: center.x, y: center.y - width * 0.9),
                      control1: CGPoint(x: center.x - width * 0.55, y: center.y + width * 0.55),
                      control2: CGPoint(x: center.x - width * 0.75, y: center.y))
        return path
    }
}

nonisolated private enum PawSide {
    case left, right

    /// Where the paw is drawn, and the shoulder its arm grows from, on the canvas.
    var rest: CGPoint { self == .left ? CGPoint(x: 330, y: 864) : CGPoint(x: 694, y: 864) }
    var shoulder: CGPoint { self == .left ? CGPoint(x: 300, y: 690) : CGPoint(x: 724, y: 690) }

    func paw(of pose: BearPose) -> PawPose { self == .left ? pose.leftPaw : pose.rightPaw }

    /// Where the paw is, with every movement of the pose, on the canvas.
    func position(in pose: BearPose) -> CGPoint {
        let paw = paw(of: pose)
        let lift = (pose.handsLift + pose.pawsLift - 0.03 * pose.reach) * BearCanvas.size.height
        return CGPoint(x: rest.x + paw.dx, y: rest.y + paw.dy + lift)
    }
}

/// One paw, wherever the pose puts it; the right one can hold a hammer.
private struct BearPaw: View {
    let side: PawSide
    let pose: BearPose

    var body: some View {
        let paw = side.paw(of: pose)
        let position = side.position(in: pose)
        let anchor = BearCanvas.unitPoint(side.rest.x, side.rest.y)
        ZStack {
            // Behind the paw, in front of the arm: the handle runs through the fist.
            if side == .right, pose.hammerOpacity > 0 {
                BearHammer()
                    .opacity(pose.hammerOpacity)
            }
            ZStack {
                Image(side == .left ? .bearPawLeft : .bearPawRight)
                    .resizable()
                    .scaledToFit()
                // The palm has the paw's outline, so it covers its back completely.
                if pose.palms > 0 {
                    Image(side == .left ? .bearPalmLeft : .bearPalmRight)
                        .resizable()
                        .scaledToFit()
                        .opacity(min(1, pose.palms))
                }
            }
            .scaleEffect(paw.size * (1 + 0.16 * pose.reach), anchor: anchor)
        }
        // Paw and hammer turn as one, so the hammer stays firmly held.
        .rotationEffect(.degrees(paw.angle), anchor: anchor)
        .visualEffect { content, geometry in
            content.offset(x: (position.x - side.rest.x) / BearCanvas.size.width * geometry.size.width,
                           y: (position.y - side.rest.y) / BearCanvas.size.height * geometry.size.height)
        }
    }
}

/// A hammer held upright in the right paw at rest: a wooden handle through the fist, a little sticking out
/// below it, and a steel head fitted on top. Drawn on the bear's canvas, so it turns with the paw.
private struct BearHammer: View {
    var body: some View {
        Canvas { context, size in
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { BearCanvas.point(x, y, in: size) }
            func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
                CGRect(origin: point(x, y), size: CGSize(width: width / BearCanvas.size.width * size.width,
                                                         height: height / BearCanvas.size.height * size.height))
            }
            let unit = size.width / BearCanvas.size.width

            // The handle, light wood with a darker grain, rounded at its end.
            let handle = Path(roundedRect: rect(668, 690, 34, 290), cornerRadius: 17 * unit)
            context.fill(handle, with: .linearGradient(
                Gradient(colors: [Self.color(0xB27440), Self.color(0xE0AA6E), Self.color(0xC78A50)]),
                startPoint: point(668, 0), endPoint: point(702, 0)))
            var grain = Path()
            grain.move(to: point(679, 720))
            grain.addCurve(to: point(678, 960), control1: point(683, 800), control2: point(674, 880))
            grain.move(to: point(691, 740))
            grain.addCurve(to: point(692, 950), control1: point(688, 820), control2: point(695, 890))
            context.stroke(grain, with: .color(Self.color(0x8F5A30).opacity(0.55)), lineWidth: 3 * unit)
            context.stroke(handle, with: .color(Self.color(0x7A4A26)), lineWidth: 3 * unit)

            // The steel head, shaped like the app's hammer icon held upright: a rounded block over the handle's
            // top, so there's no gap, a claw curving down on the left, and a neck out to a squared striking face
            // on the right.
            var block = Path()
            block.move(to: point(650, 712))
            block.addLine(to: point(650, 664))
            block.addQuadCurve(to: point(676, 646), control: point(652, 646))
            block.addLine(to: point(708, 646))
            block.addQuadCurve(to: point(724, 662), control: point(724, 646))
            block.addLine(to: point(724, 712))
            block.closeSubpath()
            var claw = Path()
            claw.move(to: point(656, 650))
            claw.addCurve(to: point(574, 718), control1: point(606, 646), control2: point(574, 676))
            claw.addQuadCurve(to: point(592, 716), control: point(584, 724))
            claw.addCurve(to: point(656, 690), control1: point(600, 692), control2: point(626, 686))
            claw.closeSubpath()
            let neck = Path(rect(718, 662, 34, 36))
            let face = Path(roundedRect: rect(748, 648, 40, 64), cornerRadius: 8 * unit)
            let parts = [block, claw, neck, face]
            // The outline first, all parts filled over it: only the head's outer edge stays visible.
            for part in parts {
                context.stroke(part, with: .color(Self.color(0x4A525C)), style: StrokeStyle(lineWidth: 6 * unit, lineJoin: .round))
            }
            let steel = GraphicsContext.Shading.linearGradient(
                Gradient(colors: [Self.color(0xB8C0C9), Self.color(0x87909B), Self.color(0x5F6873)]),
                startPoint: point(0, 646), endPoint: point(0, 718))
            for part in parts {
                context.fill(part, with: steel)
            }
            var shine = Path()
            shine.move(to: point(664, 658))
            shine.addLine(to: point(712, 658))
            shine.move(to: point(756, 660))
            shine.addLine(to: point(780, 660))
            context.stroke(shine, with: .color(.white.opacity(0.45)), style: StrokeStyle(lineWidth: 4 * unit, lineCap: .round))
        }
        .allowsHitTesting(false)
    }

    private static func color(_ hex: Int) -> Color {
        Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// The arms, from the shoulders to the paws. They only show once a paw leaves the belly; resting, the
/// paws seem to grow out of it, as the bear is drawn. The higher a paw is raised, the further the elbow
/// bends outward, so the arm goes around the head instead of across the face.
///
/// Shapes rather than a `Canvas`: shapes are drawn together with the paws they lead to, while a canvas is
/// painted by the app on its own and, when the phone is busy (e.g. recording the screen), can show a frame
/// late, its arms off from the paws.
private struct BearArms: View {
    let pose: BearPose

    var body: some View {
        GeometryReader { geometry in
            let width = 118 / BearCanvas.size.width * geometry.size.width
            ZStack {
                ForEach([PawSide.left, .right], id: \.self) { side in
                    let arm = BearArm(side: side, pose: pose)
                    // A shape draws past its frame, so a raised arm can curve out beyond the bear's outline.
                    ZStack {
                        arm.stroke(Self.outline, style: StrokeStyle(lineWidth: width, lineCap: .round))
                        arm.stroke(Self.fur, style: StrokeStyle(lineWidth: width * 0.84, lineCap: .round))
                    }
                    .opacity(arm.opacity)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private static let outline = Color(red: 0x53 / 255, green: 0x38 / 255, blue: 0x23 / 255)
    private static let fur = Color(red: 0x69 / 255, green: 0x48 / 255, blue: 0x2E / 255)
}

/// One arm's line, from the shoulder to the paw, on the bear's canvas.
nonisolated private struct BearArm: Shape {
    let side: PawSide
    let pose: BearPose

    /// Fades in as the paw leaves the belly.
    var opacity: Double {
        let position = side.position(in: pose)
        let distance = hypot(position.x - side.rest.x, position.y - side.rest.y)
        return min(1, max(0, (distance - 30) / 80))
    }

    func path(in rect: CGRect) -> Path {
        let size = rect.size
        let position = side.position(in: pose)
        let raised = max(0, side.rest.y - position.y)
        let outward: CGFloat = side == .left ? -1 : 1
        let paw = side.paw(of: pose)
        let elbow = CGPoint(x: (side.shoulder.x + position.x) / 2 + outward * (min(240, raised * 0.4) + paw.elbowOut),
                            y: (side.shoulder.y + position.y) / 2 + raised * 0.08)
        var arm = Path()
        arm.move(to: BearCanvas.point(side.shoulder.x, side.shoulder.y, in: size))
        arm.addQuadCurve(to: BearCanvas.point(position.x, position.y, in: size),
                         control: BearCanvas.point(elbow.x, elbow.y, in: size))
        return arm
    }
}

private func part(_ resource: ImageResource) -> some View {
    Image(resource)
        .resizable()
        .scaledToFit()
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

extension BearFigure {
    /// Where a paw is on the bear's canvas with `pose`, e.g. for a ribbon it holds (see ListEndScenes.swift).
    nonisolated static func pawPosition(isLeft: Bool, in pose: BearPose) -> CGPoint {
        (isLeft ? PawSide.left : PawSide.right).position(in: pose)
    }
}
