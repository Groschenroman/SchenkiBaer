import SwiftUI

/// A scene's canvas (see make_scenes.py) and where the bear stands on it: the bear's own canvas scaled to
/// `bearScale`, its top left at `bearOrigin`.
nonisolated struct SceneCanvas {
    let size: CGSize
    let bearOrigin: CGPoint
    let bearScale: CGFloat

    static let wrap = SceneCanvas(size: CGSize(width: 1200, height: 760), bearOrigin: CGPoint(x: 600 - 724 * 0.64 / 2, y: 24), bearScale: 0.64)
    static let cafe = SceneCanvas(size: CGSize(width: 1400, height: 880), bearOrigin: CGPoint(x: 420 - 724 * 0.66 / 2, y: 120), bearScale: 0.66)

    /// A point on the bear's canvas, on this one.
    func fromBear(_ point: CGPoint) -> CGPoint {
        CGPoint(x: bearOrigin.x + (point.x - BearCanvas.origin.x) * bearScale,
                y: bearOrigin.y + (point.y - BearCanvas.origin.y) * bearScale)
    }
}

/// Lays out a scene: its layers fill the view, the bear stands where the canvas says. `content` gets the
/// factor from canvas units to points.
private struct SceneStack<Content: View>: View {
    let canvas: SceneCanvas
    @ViewBuilder let content: (CGFloat) -> Content

    var body: some View {
        GeometryReader { geometry in
            content(geometry.size.width / canvas.size.width)
        }
        .aspectRatio(canvas.size.width / canvas.size.height, contentMode: .fit)
        // Decorative: a little scene at the end of a list.
        .accessibilityHidden(true)
    }
}

/// The moment a scene is drawn at, once it moves: when it first came into view, and now.
private struct SceneTime {
    let start: Date
    let now: Date

    var elapsed: TimeInterval { now.timeIntervalSince(start) }
}

/// Plays a scene once it has scrolled into view, and keeps it alive afterwards (blinks, steam). `content` gets
/// the time, or nil while the scene stands still: before it's seen, and always with Reduce Motion.
/// `onVisibilityChange` hears whether the scene is in view and on screen, as long as it can move.
private struct SceneClock<Content: View>: View {
    var onVisibilityChange: (Bool) -> Void = { _ in }
    @ViewBuilder let content: (SceneTime?) -> Content
    @State private var start: Date?
    @State private var isInView = false
    /// False while another tab or page covers the list.
    @State private var isOnScreen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if let start, !reduceMotion {
                TimelineView(.animation) { context in
                    content(SceneTime(start: start, now: context.date))
                }
            } else {
                content(nil)
            }
        }
        .onScrollVisibilityChange(threshold: 0.6) { isVisible in
            isInView = isVisible
            if isVisible, start == nil {
                start = .now
            }
        }
        .onAppear { isOnScreen = true }
        .onDisappear { isOnScreen = false }
        .onChange(of: isInView && isOnScreen && !reduceMotion, initial: true) { _, isVisible in
            onVisibilityChange(isVisible)
        }
    }
}

/// One layer of a scene, filling the scene's frame.
private func layer(_ resource: ImageResource) -> some View {
    Image(resource)
        .resizable()
        .scaledToFit()
}

/// The bear placed on a scene's canvas, `lift` canvas units higher, e.g. in a jump.
private struct PlacedBear: View {
    let canvas: SceneCanvas
    let pose: BearPose
    let unit: CGFloat
    var lift: CGFloat = 0

    var body: some View {
        BearFigure(pose: pose)
            .frame(width: BearCanvas.size.width * canvas.bearScale * unit,
                   height: BearCanvas.size.height * canvas.bearScale * unit)
            .offset(x: canvas.bearOrigin.x * unit, y: (canvas.bearOrigin.y - lift) * unit)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// Below the gifts: the bear behind a big present, pulling the ribbon tight into a bow. Once in view, it tugs
/// twice, the loops bouncing, and smiles at its work. While it's in view, it also jumps for joy when a gift is
/// added or changes its status, in place of the bear that would rise at the bottom of the screen (see
/// `BearStage`): twice for a gift given away.
struct WrappingBearScene: View {
    @State private var blinks = LivelyBear.naturalBlinks(after: Self.script.duration)
    @Environment(BearStage.self) private var stage: BearStage?

    /// Paws up on both sides of the bow, gripping the ribbon's ends, eyes on the knot.
    static let pulling: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: -150, dy: -330, angle: -30, size: 0.85)
        pose.rightPaw = PawPose(dx: 150, dy: -330, angle: 30, size: 0.85)
        pose.lookDown = 0.8
        pose.squint = 0.01
        pose.mouthTwist = 0.4
        pose.headTilt = -4
        return pose
    }()

    /// A tug: both paws out and up, fists tight.
    private static let tugLeft = PawPose(dx: -190, dy: -352, angle: -40, size: 0.8)
    private static let tugRight = PawPose(dx: 190, dy: -352, angle: 40, size: 0.8)

    /// Two tugs on the ribbon, a bouncy let-go after each; then a pleased look up and a smile.
    private static let script = KeyframeTimeline(initialValue: pulling) {
        KeyframeTrack(\.leftPaw) {
            LinearKeyframe(pulling.leftPaw, duration: 0.4)
            CubicKeyframe(tugLeft, duration: 0.22)
            SpringKeyframe(pulling.leftPaw, duration: 0.4, spring: .bouncy)
            LinearKeyframe(pulling.leftPaw, duration: 0.1)
            CubicKeyframe(tugLeft, duration: 0.22)
            SpringKeyframe(pulling.leftPaw, duration: 0.4, spring: .bouncy)
        }
        KeyframeTrack(\.rightPaw) {
            LinearKeyframe(pulling.rightPaw, duration: 0.4)
            CubicKeyframe(tugRight, duration: 0.22)
            SpringKeyframe(pulling.rightPaw, duration: 0.4, spring: .bouncy)
            LinearKeyframe(pulling.rightPaw, duration: 0.1)
            CubicKeyframe(tugRight, duration: 0.22)
            SpringKeyframe(pulling.rightPaw, duration: 0.4, spring: .bouncy)
        }
        // Leaning back into each tug.
        KeyframeTrack(\.headLift) {
            LinearKeyframe(0, duration: 0.4)
            CubicKeyframe(-0.01, duration: 0.22)
            SpringKeyframe(0, duration: 0.4)
            LinearKeyframe(0, duration: 0.1)
            CubicKeyframe(-0.01, duration: 0.22)
            SpringKeyframe(0, duration: 0.4)
        }
        KeyframeTrack(\.headTilt) {
            LinearKeyframe(pulling.headTilt, duration: 2.0)
            CubicKeyframe(4, duration: 0.45)
        }
        KeyframeTrack(\.lookDown) {
            LinearKeyframe(pulling.lookDown, duration: 2.0)
            CubicKeyframe(0.15, duration: 0.45)
        }
        KeyframeTrack(\.mouthTwist) {
            LinearKeyframe(pulling.mouthTwist, duration: 2.0)
            CubicKeyframe(0, duration: 0.45)
        }
        KeyframeTrack(\.squint) {
            LinearKeyframe(pulling.squint, duration: 2.0)
            CubicKeyframe(0.014, duration: 0.45)
        }
    }

    /// How large the bow's loops are: pulled smaller with each tug, bouncing back when let go.
    private static let loops = KeyframeTimeline(initialValue: CGFloat(1)) {
        LinearKeyframe(1, duration: 0.4)
        CubicKeyframe(0.84, duration: 0.22)
        SpringKeyframe(1, duration: 0.5, spring: .bouncy(extraBounce: 0.2))
        CubicKeyframe(0.84, duration: 0.22)
        SpringKeyframe(1, duration: 0.6, spring: .bouncy(extraBounce: 0.2))
    }

    /// The knot the loops are tied in, as drawn by make_scenes.py.
    private static let knot = UnitPoint(x: 600 / 1200, y: 436 / 760)

    var body: some View {
        SceneClock(onVisibilityChange: { stage?.sceneIsVisible = $0 }) { time in
            let jump = jump(at: time)
            scene(
                pose: pose(at: time, jumping: jump.joy),
                loops: Self.loops.value(time: min(time?.elapsed ?? 0, Self.loops.duration)) * jump.loops,
                lift: jump.lift
            )
        }
    }

    private func pose(at time: SceneTime?, jumping joy: CGFloat) -> BearPose {
        guard let time else { return Self.pulling }
        var pose = Self.script.value(time: min(time.elapsed, Self.script.duration))
        pose.eyeOpenness = min(pose.eyeOpenness, LivelyBear.eyeOpenness(at: time.elapsed, blinks: blinks))
        // A beaming face while jumping.
        pose.squint = max(pose.squint, 0.014 * joy)
        pose.browLift -= 0.01 * joy
        pose.lookDown *= 1 - 0.7 * joy
        pose.mouthTwist *= 1 - joy
        return pose
    }

    /// The jump for the latest act, if it's still going on: how high the bear is, how big the loops (they
    /// bounce), and how much it beams, from 0 to 1.
    private func jump(at time: SceneTime?) -> (lift: CGFloat, loops: CGFloat, joy: CGFloat) {
        guard let time, let cue = stage?.sceneCue else { return (0, 1, 0) }
        let elapsed = time.now.timeIntervalSince(cue.start)
        let hops = cue.act == .giveAway ? Self.doubleHop : Self.hop
        guard elapsed >= 0, elapsed < hops.duration + 0.4 else { return (0, 1, 0) }
        let lift = hops.value(time: min(elapsed, hops.duration))
        let joy = CGFloat(min(1, elapsed / 0.15, max(0, (hops.duration + 0.4 - elapsed) / 0.3)))
        return (lift, 1 + lift / 600, joy)
    }

    /// A jump for joy: up, and down again with a little bounce, in canvas units.
    private static let hop = KeyframeTimeline(initialValue: CGFloat(0)) {
        CubicKeyframe(70, duration: 0.2)
        SpringKeyframe(0, duration: 0.55, spring: .bouncy)
    }

    private static let doubleHop = KeyframeTimeline(initialValue: CGFloat(0)) {
        CubicKeyframe(70, duration: 0.2)
        CubicKeyframe(0, duration: 0.2)
        CubicKeyframe(90, duration: 0.22)
        SpringKeyframe(0, duration: 0.6, spring: .bouncy)
    }

    /// The ribbon's ends follow the paws; the loops get narrower faster than they get lower.
    private func scene(pose: BearPose, loops: CGFloat, lift: CGFloat) -> some View {
        SceneStack(canvas: .wrap) { unit in
            ZStack {
                layer(.wrapShadow)
                PlacedBear(canvas: .wrap, pose: pose, unit: unit, lift: lift)
                layer(.wrapBox)
                RibbonEnds(pose: pose, lift: lift)
                    .stroke(Self.honey, style: StrokeStyle(lineWidth: 30 * unit, lineCap: .round))
                layer(.wrapBowLoops)
                    .scaleEffect(x: loops, y: 0.5 + loops / 2, anchor: Self.knot)
                layer(.wrapSpool)
            }
        }
    }

    private static let honey = Color(red: 0xE8 / 255, green: 0xA9 / 255, blue: 0x3C / 255)
}

/// The ribbon's two ends, from the knot on the lid up to the bear's paws, sagging a little.
nonisolated private struct RibbonEnds: Shape {
    let pose: BearPose
    /// How far the bear is lifted, in canvas units.
    var lift: CGFloat = 0
    /// The knot on the lid, as drawn by make_scenes.py.
    private static let knot = CGPoint(x: 600, y: 436)

    func path(in rect: CGRect) -> Path {
        let canvas = SceneCanvas.wrap
        let scale = rect.width / canvas.size.width
        func point(_ p: CGPoint) -> CGPoint { CGPoint(x: rect.minX + p.x * scale, y: rect.minY + p.y * scale) }
        var path = Path()
        for isLeft in [true, false] {
            var paw = canvas.fromBear(BearFigure.pawPosition(isLeft: isLeft, in: pose))
            paw.y -= lift
            // Ends at the paw's inner edge, so the paw seems to hold it rather than lie under it.
            let end = CGPoint(x: paw.x + (isLeft ? 26 : -26), y: paw.y + 6)
            let sag = CGPoint(x: (Self.knot.x + end.x) / 2, y: max(Self.knot.y, end.y) + 14)
            path.move(to: point(Self.knot))
            path.addQuadCurve(to: point(end), control: point(sag))
        }
        return path
    }
}

/// Below the people: the bear and an alpaca at a café table, looking at a sketch of a present. Once in view,
/// the bear taps the sketch and looks up at the alpaca, which nods twice; then both look at the sketch again.
/// Steam keeps rising from the cups, swaying.
struct CafeScene: View {
    @State private var bearBlinks = LivelyBear.naturalBlinks(after: Self.bearScript.duration)
    @State private var alpacaBlinks = [2.9] + LivelyBear.naturalBlinks(after: Self.alpacaScript.duration + 0.8)

    /// One paw on the mug, the other pointing down at the sketch from just above the table, eyes on it. Both
    /// paws stay above the table's edge: the bear sits behind the table, which covers whatever is lower.
    static let pointing: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: 76, dy: -248, angle: 10, size: 0.85)
        pose.rightPaw = PawPose(dx: 155, dy: -305, angle: 55, size: 0.8)
        pose.look = 0.015
        pose.lookDown = 0.45
        pose.headTilt = 6
        pose.squint = 0.006
        return pose
    }()

    /// Taps the sketch twice, then looks up at the alpaca with a smile while it nods, and back down.
    private static let bearScript = KeyframeTimeline(initialValue: pointing) {
        KeyframeTrack(\.rightPaw) {
            LinearKeyframe(pointing.rightPaw, duration: 0.4)
            CubicKeyframe(tap, duration: 0.14)
            CubicKeyframe(pointing.rightPaw, duration: 0.16)
            CubicKeyframe(tap, duration: 0.14)
            CubicKeyframe(pointing.rightPaw, duration: 0.16)
        }
        KeyframeTrack(\.look) {
            LinearKeyframe(pointing.look, duration: 1.2)
            CubicKeyframe(0.035, duration: 0.4)
            LinearKeyframe(0.035, duration: 2.0)
            CubicKeyframe(pointing.look, duration: 0.5)
        }
        KeyframeTrack(\.lookDown) {
            LinearKeyframe(pointing.lookDown, duration: 1.2)
            CubicKeyframe(0.05, duration: 0.4)
            LinearKeyframe(0.05, duration: 2.0)
            CubicKeyframe(pointing.lookDown, duration: 0.5)
        }
        KeyframeTrack(\.headTurn) {
            LinearKeyframe(0, duration: 1.2)
            CubicKeyframe(0.15, duration: 0.4)
            LinearKeyframe(0.15, duration: 2.0)
            CubicKeyframe(0, duration: 0.5)
        }
        KeyframeTrack(\.squint) {
            LinearKeyframe(pointing.squint, duration: 1.5)
            CubicKeyframe(0.014, duration: 0.3)
            LinearKeyframe(0.014, duration: 1.8)
            CubicKeyframe(pointing.squint, duration: 0.5)
        }
    }

    /// The pointing paw, down on the sketch.
    private static let tap = PawPose(dx: 155, dy: -290, angle: 58, size: 0.8)

    /// The alpaca: turned toward the sketch, then to the bear, nodding twice, and back to the sketch.
    private static let alpacaScript = KeyframeTimeline(initialValue: AlpacaPose.atSketch) {
        KeyframeTrack(\.tilt) {
            LinearKeyframe(-10, duration: 1.4)
            CubicKeyframe(-4, duration: 0.4)
            LinearKeyframe(-4, duration: 1.8)
            CubicKeyframe(-10, duration: 0.5)
        }
        KeyframeTrack(\.gaze) {
            LinearKeyframe(0, duration: 1.4)
            CubicKeyframe(1, duration: 0.3)
            LinearKeyframe(1, duration: 1.9)
            CubicKeyframe(0, duration: 0.5)
        }
        // Two nods: the head dips and comes back up, a little bouncy.
        KeyframeTrack(\.nod) {
            LinearKeyframe(0, duration: 1.9)
            CubicKeyframe(16, duration: 0.2)
            SpringKeyframe(0, duration: 0.32, spring: .bouncy)
            CubicKeyframe(16, duration: 0.2)
            SpringKeyframe(0, duration: 0.32, spring: .bouncy)
        }
    }

    /// The base of the alpaca's neck, which its head turns around; the alpaca stands 60 units left of where
    /// make_scenes.py draws it (ALPACA_SHIFT).
    private static let neckBase = UnitPoint(x: (1000 - 60) / 1400, y: 470 / 880)
    /// The middle of the alpaca's eyes, where they close to blink.
    private static let eyeLine = UnitPoint(x: (1000 - 60) / 1400, y: 228 / 880)
    /// How high the steam rises, in canvas units, the length of one of its bends, and how long a bend takes
    /// to travel that far up.
    private static let steamRise: CGFloat = 84
    private static let steamWave: CGFloat = 60
    private static let steamPeriod: TimeInterval = 1.8

    var body: some View {
        SceneClock { time in
            scene(time: time?.elapsed)
        }
    }

    private func scene(time: TimeInterval?) -> some View {
        let now = time ?? 0
        var bear = Self.bearScript.value(time: min(now, Self.bearScript.duration))
        let alpaca = Self.alpacaScript.value(time: min(now, Self.alpacaScript.duration))
        var alpacaEyes: CGFloat = 1
        if time != nil {
            bear.eyeOpenness = min(bear.eyeOpenness, LivelyBear.eyeOpenness(at: now, blinks: bearBlinks))
            alpacaEyes = LivelyBear.eyeOpenness(at: now, blinks: alpacaBlinks)
        }
        // Eyes on the sketch, down and left, or on the bear, straight left.
        let look = CGSize(width: -6 - 4 * alpaca.gaze, height: 6 - 7 * alpaca.gaze)
        return SceneStack(canvas: .cafe) { unit in
            ZStack {
                layer(.cafeWall)
                layer(.cafeLamp)
                layer(.alpacaBody)
                ZStack {
                    layer(.alpacaHead)
                    layer(.alpacaEyes)
                        .scaleEffect(x: 1, y: max(alpacaEyes, 0.08), anchor: Self.eyeLine)
                        .offset(x: look.width * unit, y: look.height * unit)
                }
                .offset(y: alpaca.nod * unit)
                .rotationEffect(.degrees(alpaca.tilt), anchor: Self.neckBase)
                PlacedBear(canvas: .cafe, pose: bear, unit: unit)
                layer(.cafeTable)
                layer(.cafeCups)
                layer(.cafeSketch)
                steam(time: time)
            }
        }
    }

    /// Wisps of steam above the cups. Moving, their bends travel upward, so they sway as they rise.
    private func steam(time: TimeInterval?) -> some View {
        Canvas { context, size in
            let scale = size.width / SceneCanvas.cafe.size.width
            for (index, base) in Self.steamBases.enumerated() {
                // Each wisp a little out of step with the others.
                let phase = (time ?? 0) / Self.steamPeriod * 2 * .pi + Double(index) * 1.7
                var wisp = Path()
                let steps = 24
                for step in 0...steps {
                    let rise = CGFloat(step) / CGFloat(steps) * Self.steamRise
                    // Wider bends further up, as steam spreads.
                    let amplitude = 4 + 8 * rise / Self.steamRise
                    let x = base.x + amplitude * sin(rise / Self.steamWave * 2 * .pi - phase)
                    let point = CGPoint(x: x * scale, y: (base.y - rise) * scale)
                    if step == 0 { wisp.move(to: point) } else { wisp.addLine(to: point) }
                }
                // Faint where it leaves the cup, clearest a little above, gone at the top.
                let shading = GraphicsContext.Shading.linearGradient(
                    Gradient(stops: [.init(color: .white.opacity(0.15), location: 0),
                                     .init(color: .white.opacity(0.6), location: 0.3),
                                     .init(color: .white.opacity(0), location: 1)]),
                    startPoint: CGPoint(x: base.x * scale, y: base.y * scale),
                    endPoint: CGPoint(x: base.x * scale, y: (base.y - Self.steamRise) * scale))
                context.stroke(wisp, with: shading, style: StrokeStyle(lineWidth: 9 * scale, lineCap: .round, lineJoin: .round))
            }
        }
        .allowsHitTesting(false)
    }

    /// Where the wisps start: two above the bear's mug, two above the alpaca's cup.
    private static let steamBases = [CGPoint(x: 404, y: 486), CGPoint(x: 436, y: 482),
                                     CGPoint(x: 966, y: 512), CGPoint(x: 996, y: 508)]
}

/// How the alpaca's head moves: `tilt` in degrees around the base of its neck, `nod` how far the head dips,
/// in canvas units, and `gaze` where its eyes look, from 0 (the sketch) to 1 (the bear).
nonisolated private struct AlpacaPose: Animatable {
    var tilt: Double
    var nod: CGFloat
    var gaze: CGFloat

    static let atSketch = AlpacaPose(tilt: -10, nod: 0, gaze: 0)

    var animatableData: AnimatablePair<Double, AnimatablePair<CGFloat, CGFloat>> {
        get { AnimatablePair(tilt, AnimatablePair(nod, gaze)) }
        set {
            tilt = newValue.first
            nod = newValue.second.first
            gaze = newValue.second.second
        }
    }
}

extension View {
    /// A scene as the last row of a list: centered, not too wide, on the list's background, and swiping on it
    /// changes tabs like the background does.
    func listEndScene() -> some View {
        frame(maxWidth: 340)
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            .padding(.bottom, 24)
            .contentShape(Rectangle())
            .swipesBetweenTabs()
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}

#Preview {
    VStack(spacing: 30) {
        WrappingBearScene()
        CafeScene()
    }
    .padding()
    .background(Color.appBackground)
}
