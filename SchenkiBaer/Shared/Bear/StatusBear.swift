import SwiftUI

extension BearPoseCatalog {
    /// Paws clasped, smiling, eyes up at the light bulb glowing above its head: "I've got an idea!"
    static let brightIdea: BearPose = {
        var pose = clasped
        pose.lookDown = -1.5
        pose.look = 0.03
        pose.browLift = -0.012
        pose.squint = 0.006
        pose.headTilt = 3
        return pose
    }()

    /// Paws on the belly, head turned toward the calendar on the wall, smiling at the day ahead.
    static let checkingCalendar: BearPose = {
        var pose = BearPose.emptyPawed
        pose.headTurn = 0.3
        pose.look = 0.02
        pose.lookDown = -0.35
        pose.squint = 0.008
        pose.headTilt = 4
        return pose
    }()

    /// Head bent over a sheet nearly folded into a paper hat, held in both paws, tongue poking out: a tricky
    /// bit of handiwork.
    static let folding: BearPose = {
        var pose = BearPose.emptyPawed
        // Small fists at the brim's ends, so the paper between them shows.
        pose.leftPaw = PawPose(dx: -44, dy: -10, angle: 18, size: 0.8)
        pose.rightPaw = PawPose(dx: 44, dy: -10, angle: -18, size: 0.8)
        pose.paperHatOpacity = 1
        pose.tongue = 1
        pose.lookDown = 0.9
        pose.headPitch = 0.5
        pose.browLift = 0.006
        pose.headTilt = -5
        return pose
    }()

    /// Holding the present up high, so its bow shows above the paws, smiling a little wider: "All wrapped up."
    static let holdingPresent: BearPose = {
        var pose = BearPose()
        pose.handsLift = -0.07
        pose.squint = 0.008
        pose.headTilt = -3
        return pose
    }()

    /// Paws clasped, eyes shut with a broad smile, head tilted, a heart above: beaming after giving a present
    /// away.
    static let beaming: BearPose = {
        var pose = clasped
        pose.eyeOpenness = 0.05
        pose.squint = 0.014
        pose.headTilt = 5
        pose.headLift = 0.008
        pose.blush = 0.4
        return pose
    }()

    /// The pose that stands for a gift's status, in place of a photo.
    static func pose(for status: GiftStatus) -> BearPose {
        switch status {
        case .idea: brightIdea
        case .ordered: checkingCalendar
        case .inProgress: folding
        case .ready: holdingPresent
        case .given: beaming
        }
    }
}

/// The bear in the pose of a gift's status, with the thing that goes with it (a light bulb, a calendar, a
/// heart), for gifts without a photo. Changing the status swaps the pose with a little hop, or a fade with
/// Reduce Motion.
struct StatusBear: View {
    enum Framing {
        /// Head, paws and chest, for small thumbnails where the whole bear would be too tiny to read.
        case upperBody
        /// The whole bear, standing on the bottom edge.
        case whole
        /// The whole bear in the middle, for a tall, narrow view, where the upper body on the bottom edge would
        /// leave a long empty strip above it.
        case wholeCentered
    }

    let status: GiftStatus
    var framing = Framing.whole
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let placement = StatusScene.Placement(region: region, in: geometry.size, centered: framing == .wholeCentered)
            ZStack(alignment: .topLeading) {
                StatusScene(status: status, placement: placement, layer: .behind)
                BearFigure(pose: BearPoseCatalog.pose(for: status))
                    .frame(width: BearCanvas.size.width * placement.scale, height: BearCanvas.size.height * placement.scale)
                    .offset(x: placement.origin.x, y: placement.origin.y)
                StatusScene(status: status, placement: placement, layer: .inFront)
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
            .id(status)
            .transition(
                reduceMotion
                    ? .opacity
                    : .asymmetric(insertion: .scale(scale: 0.8, anchor: .bottom).combined(with: .opacity), removal: .opacity)
            )
        }
        .animation(.spring(duration: 0.45, bounce: 0.4), value: status)
        // Decorative: the status is always written next to it.
        .accessibilityHidden(true)
    }

    /// The part of the bear's canvas to show, fitted into the view: the upper body, or the whole bear standing
    /// a little above the bottom edge. Either reaches out to the thing beside or above the bear.
    private var region: CGRect {
        let props = StatusScene.bounds(for: status)
        switch framing {
        case .upperBody:
            // Down to the chest; further for what the paws hold, so the present's bow and the paper hat show.
            let bottom: CGFloat = switch status {
            case .inProgress: 960
            case .ready: 790
            default: 690
            }
            let base = CGRect(x: 150, y: -6, width: 724, height: bottom + 6)
            return props.map { base.union($0.insetBy(dx: -12, dy: -12)) } ?? base
        case .whole, .wholeCentered:
            let base = CGRect(x: 150, y: -45, width: 724, height: 1181)
            return props.map { base.union($0.insetBy(dx: -24, dy: -24)) } ?? base
        }
    }
}

/// What goes with a status's pose, around the bear: a glowing light bulb above its head (idea), a calendar on
/// the wall beside it (ordered), a heart above it (given). Drawn on the bear's canvas, which reaches beyond
/// the bear's own frame here, e.g. above its ears.
private struct StatusScene: View {
    let status: GiftStatus
    let placement: Placement
    let layer: Layer

    enum Layer {
        /// Behind the bear, as on the wall.
        case behind
        /// In front of it.
        case inFront
    }

    /// Where the bear's canvas sits in the view: its top left corner (the canvas point 150, 40) and its scale.
    struct Placement {
        let origin: CGPoint
        let scale: CGFloat

        /// Fits `region` of the canvas into a view of `size`, centered sideways, on the bottom edge: in a view
        /// taller than the region, the room left over goes above, and the bear's body runs on to the bottom.
        /// `centered` puts the region in the middle instead, with the room shared above and below.
        init(region: CGRect, in size: CGSize, centered: Bool = false) {
            let scale = min(size.width / region.width, size.height / region.height)
            let left = (size.width - region.width * scale) / 2
            let room = size.height - region.height * scale
            let top = centered ? room / 2 : room
            self.scale = scale
            origin = CGPoint(x: left - (region.minX - BearCanvas.origin.x) * scale,
                             y: top - (region.minY - BearCanvas.origin.y) * scale)
        }

        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: origin.x + (x - BearCanvas.origin.x) * scale, y: origin.y + (y - BearCanvas.origin.y) * scale)
        }
    }

    /// The area the status's thing takes on the canvas, so the framing can include it.
    static func bounds(for status: GiftStatus) -> CGRect? {
        switch status {
        case .idea: CGRect(x: 545, y: -222, width: 290, height: 290)
        case .ordered: CGRect(x: 754, y: 0, width: 250, height: 262)
        case .given: CGRect(x: 395, y: -176, width: 230, height: 222)
        case .inProgress, .ready: nil
        }
    }

    var body: some View {
        Canvas { context, _ in
            switch (status, layer) {
            case (.idea, .inFront): drawBulb(in: context)
            case (.ordered, .behind): drawCalendar(in: context)
            case (.given, .inFront): drawHeart(in: context)
            default: break
            }
        }
        .allowsHitTesting(false)
    }

    private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { placement.point(x, y) }

    private func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
        CGRect(origin: point(x, y), size: CGSize(width: width * placement.scale, height: height * placement.scale))
    }

    /// A light bulb, glowing, above the bear's head to the right, with rays around it.
    private func drawBulb(in context: GraphicsContext) {
        let center = CGPoint(x: 690, y: -86)
        let k: CGFloat = 1.35
        let unit = placement.scale * k
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            placement.point(center.x + (x - center.x) * k, center.y + (y - center.y) * k)
        }
        func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
            CGRect(origin: point(x, y), size: CGSize(width: width * unit, height: height * unit))
        }
        // The glow around it.
        let glowRadius = 125 * unit
        let glowCenter = point(center.x, center.y)
        context.fill(Path(ellipseIn: CGRect(x: glowCenter.x - glowRadius, y: glowCenter.y - glowRadius, width: glowRadius * 2, height: glowRadius * 2)),
                     with: .radialGradient(Gradient(colors: [Self.color(0xFFF1B8).opacity(0.9), Self.color(0xFFE68A).opacity(0)]),
                                           center: glowCenter, startRadius: 0, endRadius: glowRadius))
        // Rays.
        var rays = Path()
        for angle in stride(from: -150.0, through: -30.0, by: 30.0) + [0, 180] {
            let radians = angle * .pi / 180
            rays.move(to: point(center.x + cos(radians) * 76, center.y + sin(radians) * 76))
            rays.addLine(to: point(center.x + cos(radians) * 98, center.y + sin(radians) * 98))
        }
        context.stroke(rays, with: .color(Self.color(0xE8A93C)), style: StrokeStyle(lineWidth: 11 * unit, lineCap: .round))
        // The glass: round on top, narrowing to the neck.
        var glass = Path()
        glass.move(to: point(center.x - 28, center.y + 62))
        glass.addCurve(to: point(center.x - 58, center.y), control1: point(center.x - 30, center.y + 40), control2: point(center.x - 58, center.y + 28))
        glass.addCurve(to: point(center.x, center.y - 60), control1: point(center.x - 58, center.y - 34), control2: point(center.x - 32, center.y - 60))
        glass.addCurve(to: point(center.x + 58, center.y), control1: point(center.x + 32, center.y - 60), control2: point(center.x + 58, center.y - 34))
        glass.addCurve(to: point(center.x + 28, center.y + 62), control1: point(center.x + 58, center.y + 28), control2: point(center.x + 30, center.y + 40))
        glass.closeSubpath()
        context.fill(glass, with: .radialGradient(Gradient(colors: [Self.color(0xFFFBE6), Self.color(0xFFE27A)]),
                                                  center: point(center.x - 14, center.y - 20), startRadius: 0, endRadius: 70 * unit))
        context.stroke(glass, with: .color(Self.color(0xC98A1E)), lineWidth: 5 * unit)
        // The glowing filament.
        var filament = Path()
        filament.move(to: point(center.x - 16, center.y + 46))
        filament.addLine(to: point(center.x - 16, center.y + 8))
        filament.addCurve(to: point(center.x + 16, center.y + 8), control1: point(center.x - 10, center.y - 14), control2: point(center.x + 10, center.y - 14))
        filament.addLine(to: point(center.x + 16, center.y + 46))
        context.stroke(filament, with: .color(Self.color(0xE8892A)), style: StrokeStyle(lineWidth: 6 * unit, lineCap: .round, lineJoin: .round))
        // A shine on the glass.
        var shine = Path()
        shine.move(to: point(center.x - 38, center.y - 4))
        shine.addQuadCurve(to: point(center.x - 14, center.y - 40), control: point(center.x - 38, center.y - 32))
        context.stroke(shine, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 8 * unit, lineCap: .round))
        // The screw base: three gray rings and a dark tip.
        for ring in 0..<3 {
            let y = center.y + 62 + CGFloat(ring) * 15
            context.fill(Path(roundedRect: rect(center.x - 30, y, 60, 14), cornerRadius: 6 * unit),
                         with: .color(Self.color(ring == 1 ? 0x8E97A2 : 0xB3BBC4)))
        }
        context.fill(Path(ellipseIn: rect(center.x - 13, center.y + 104, 26, 16)), with: .color(Self.color(0x4A525C)))
    }

    /// A tear-off calendar on the wall to the bear's right: a violet top with two rings, a big day, and a
    /// honey circle around it.
    private func drawCalendar(in context: GraphicsContext) {
        let k: CGFloat = 1.35
        let unit = placement.scale * k
        let x: CGFloat = 0, y: CGFloat = 0, width: CGFloat = 172, height: CGFloat = 186
        // Drawn at its own size from (0, 0), then scaled up and moved beside the bear's head.
        func point(_ px: CGFloat, _ py: CGFloat) -> CGPoint { placement.point(766 + px * k, 16 + py * k) }
        func rect(_ rx: CGFloat, _ ry: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
            CGRect(origin: point(rx, ry), size: CGSize(width: width * unit, height: height * unit))
        }
        // A soft shadow on the wall.
        context.fill(Path(roundedRect: rect(x + 8, y + 10, width, height), cornerRadius: 18 * unit), with: .color(.black.opacity(0.12)))
        context.fill(Path(roundedRect: rect(x, y, width, height), cornerRadius: 18 * unit), with: .color(Self.color(0xFFFDF8)))
        // The violet top band.
        var band = Path(roundedRect: rect(x, y, width, 52), cornerRadii: RectangleCornerRadii(topLeading: 18 * unit, topTrailing: 18 * unit))
        band.closeSubpath()
        context.fill(band, with: .color(Self.color(0x8B5CD6)))
        // The rings it hangs from.
        for ringX in [x + 46, x + width - 46] {
            context.fill(Path(roundedRect: rect(ringX - 8, y - 16, 16, 34), cornerRadius: 8 * unit), with: .color(Self.color(0x4A525C)))
        }
        // A grid of days, one circled.
        for row in 0..<3 {
            for column in 0..<4 {
                let dot = CGPoint(x: x + 32 + CGFloat(column) * 36, y: y + 86 + CGFloat(row) * 36)
                let isCircled = row == 1 && column == 2
                context.fill(Path(ellipseIn: rect(dot.x - 9, dot.y - 9, 18, 18)),
                             with: .color(Self.color(isCircled ? 0xE8A93C : 0xC9BFD9)))
                if isCircled {
                    context.stroke(Path(ellipseIn: rect(dot.x - 22, dot.y - 22, 44, 44)),
                                   with: .color(Self.color(0xE8A93C)), lineWidth: 6 * unit)
                }
            }
        }
    }

    /// A pink heart floating above the bear's head, with a shine.
    private func drawHeart(in context: GraphicsContext) {
        let k: CGFloat = 1.5
        let unit = placement.scale * k
        let cx: CGFloat = 0, top: CGFloat = 0
        // Drawn at its own size around (0, 0), then scaled up and moved above the bear's head.
        func point(_ px: CGFloat, _ py: CGFloat) -> CGPoint { placement.point(510 + px * k, -164 + py * k) }
        var heart = Path()
        heart.move(to: point(cx, top + 130))
        heart.addCurve(to: point(cx - 74, top + 32), control1: point(cx - 40, top + 100), control2: point(cx - 76, top + 72))
        heart.addCurve(to: point(cx, top + 20), control1: point(cx - 72, top - 8), control2: point(cx - 18, top - 14))
        heart.addCurve(to: point(cx + 74, top + 32), control1: point(cx + 18, top - 14), control2: point(cx + 72, top - 8))
        heart.addCurve(to: point(cx, top + 130), control1: point(cx + 76, top + 72), control2: point(cx + 40, top + 100))
        heart.closeSubpath()
        context.fill(heart, with: .linearGradient(Gradient(colors: [Self.color(0xFF8FAE), Self.color(0xE0456E)]),
                                                  startPoint: point(cx - 40, top), endPoint: point(cx + 40, top + 130)))
        var shine = Path()
        shine.move(to: point(cx - 52, top + 42))
        shine.addQuadCurve(to: point(cx - 26, top + 14), control: point(cx - 50, top + 18))
        context.stroke(shine, with: .color(.white.opacity(0.75)), style: StrokeStyle(lineWidth: 9 * unit, lineCap: .round))
    }

    private static func color(_ hex: Int) -> Color {
        Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

#Preview {
    HStack {
        ForEach(GiftStatus.allCases) { status in
            VStack {
                StatusBear(status: status, framing: .upperBody)
                    .frame(width: 84, height: 88)
                    .background(StatusBackground(status: status))
                    .clipShape(.rect(cornerRadius: 10))
                StatusBear(status: status)
                    .frame(width: 64, height: 110)
                    .background(StatusBackground(status: status))
            }
        }
    }
}
