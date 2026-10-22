import SwiftUI

/// A gift's status icon. When the status changes, the new icon plays its own little animation right where it is:
/// the bulb sends out light rays that scatter into dots, the box hops and wiggles in anticipation, the hammer
/// hammers, the gift spins up into the air among twinkling stars, and the checkmark seal bursts into confetti.
struct StatusIcon: View {
    let status: GiftStatus
    /// The icon's point size. The animations scale with it.
    let size: CGFloat
    /// How often each status's animation has played; changing a count plays it.
    @State private var plays: [GiftStatus: Int] = [:]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(systemName: status.systemImage)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(.tint)
            .contentTransition(.symbolEffect(.replace))
            .animation(.snappy, value: status)
            // Bulb: lights up while the rays go out.
            .keyframeAnimator(initialValue: Motion(), trigger: plays[.idea]) { icon, motion in
                motion.apply(to: icon, size: size)
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    SpringKeyframe(1.2, duration: 0.15)
                    SpringKeyframe(1, duration: 0.5, spring: .bouncy)
                }
            }
            // Box: a little hop, then a happy wiggle.
            .keyframeAnimator(initialValue: Motion(), trigger: plays[.ordered]) { icon, motion in
                motion.apply(to: icon, size: size)
            } keyframes: { _ in
                KeyframeTrack(\.lift) {
                    CubicKeyframe(-0.65, duration: 0.18)
                    SpringKeyframe(0, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\.tilt) {
                    LinearKeyframe(0, duration: 0.3)
                    CubicKeyframe(-16, duration: 0.09)
                    CubicKeyframe(14, duration: 0.11)
                    CubicKeyframe(-11, duration: 0.11)
                    CubicKeyframe(8, duration: 0.1)
                    CubicKeyframe(-4, duration: 0.09)
                    CubicKeyframe(0, duration: 0.08)
                }
            }
            // Hammer: three strokes, swinging around the end of the handle. Raised slowly, brought down fast.
            .keyframeAnimator(initialValue: Motion(), trigger: plays[.inProgress]) { icon, motion in
                icon.rotationEffect(.degrees(motion.tilt), anchor: .bottomLeading)
            } keyframes: { _ in
                KeyframeTrack(\.tilt) {
                    CubicKeyframe(-28, duration: 0.14)
                    CubicKeyframe(10, duration: 0.07)
                    CubicKeyframe(0, duration: 0.06)
                    CubicKeyframe(-28, duration: 0.14)
                    CubicKeyframe(10, duration: 0.07)
                    CubicKeyframe(0, duration: 0.06)
                    CubicKeyframe(-28, duration: 0.14)
                    CubicKeyframe(10, duration: 0.07)
                    CubicKeyframe(0, duration: 0.06)
                }
            }
            // Gift: two turns while it soars up and floats back down.
            .keyframeAnimator(initialValue: Motion(), trigger: plays[.ready]) { icon, motion in
                motion.apply(to: icon, size: size)
            } keyframes: { _ in
                KeyframeTrack(\.spin) {
                    CubicKeyframe(720, duration: 0.9)
                    LinearKeyframe(0, duration: 0.001)
                }
                KeyframeTrack(\.lift) {
                    CubicKeyframe(-0.7, duration: 0.4)
                    SpringKeyframe(0, duration: 0.6, spring: .smooth)
                }
            }
            // Checkmark seal: pops while the confetti flies.
            .keyframeAnimator(initialValue: Motion(), trigger: plays[.given]) { icon, motion in
                motion.apply(to: icon, size: size)
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    SpringKeyframe(1.25, duration: 0.12)
                    SpringKeyframe(1, duration: 0.5, spring: .bouncy)
                }
            }
            .overlay {
                StatusEffect(kind: StatusEffect.Kind(status), size: size, trigger: plays[status, default: 0])
                    .frame(width: size * 5, height: size * 5)
            }
            .onChange(of: status) { _, status in
                guard !reduceMotion else { return }
                // Starts once the new symbol is in and a swiped card has slid back, so it's seen in full.
                Task {
                    try? await Task.sleep(for: .seconds(0.35))
                    plays[status, default: 0] += 1
                }
            }
            .sensoryFeedback(trigger: status) { _, status in
                status == .given ? .success : .selection
            }
            .accessibilityHidden(true)
    }

    /// How the icon moves. `lift` is in icon sizes, upwards negative; angles are in degrees.
    nonisolated private struct Motion {
        var lift: CGFloat = 0
        var tilt: Double = 0
        var spin: Double = 0
        var scale: CGFloat = 1

        func apply(to icon: some View, size: CGFloat) -> some View {
            icon
                .scaleEffect(scale)
                .rotation3DEffect(.degrees(spin), axis: (x: 0, y: 1, z: 0))
                .rotationEffect(.degrees(tilt))
                .offset(y: lift * size)
        }
    }
}

/// The particles around a status icon: light rays, twinkling stars or confetti. Plays once each time
/// `trigger` changes, drawn in a frame a few times the icon's size so it can spill out around it.
private struct StatusEffect: View {
    enum Kind {
        case rays, stars, confetti, none

        init(_ status: GiftStatus) {
            switch status {
            case .idea: self = .rays
            case .ready: self = .stars
            case .given: self = .confetti
            case .ordered, .inProgress: self = .none
            }
        }

        var duration: TimeInterval {
            switch self {
            case .rays: 0.8
            case .stars: 1.1
            case .confetti: 1.3
            case .none: 0
            }
        }
    }

    let kind: Kind
    let size: CGFloat
    let trigger: Int
    @State private var start: Date?
    @Environment(\.colorScheme) private var colorScheme

    private static let honey = Color(red: 0.91, green: 0.66, blue: 0.24)

    /// Four particle colors that all stand out on the cards: cream and light fur on dark, deeper tones on light.
    private var palette: [Color] {
        colorScheme == .dark
            ? [.accentColor, Self.honey, Color(red: 0.98, green: 0.93, blue: 0.85), .fur]
            : [.accentColor, Self.honey, Color(red: 0.72, green: 0.61, blue: 0.95), Color(red: 0.54, green: 0.35, blue: 0.23)]
    }

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { timeline in
            Canvas { context, canvasSize in
                guard let start else { return }
                let progress = timeline.date.timeIntervalSince(start) / kind.duration
                guard progress < 1 else { return }
                let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
                switch kind {
                case .rays: drawRays(in: &context, center: center, progress: progress)
                case .stars: drawStars(in: &context, center: center, progress: progress)
                case .confetti: drawConfetti(in: &context, center: center, time: progress * kind.duration)
                case .none: break
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) {
            guard kind != .none else { return }
            start = .now
            Task {
                try? await Task.sleep(for: .seconds(kind.duration))
                start = nil
            }
        }
    }

    /// Eight rays shoot out from the bulb and shrink into dots as they drift away.
    private func drawRays(in context: inout GraphicsContext, center: CGPoint, progress: Double) {
        let radius = size * 0.5
        let p = CGFloat(progress)
        // Grow during the first quarter, then shrink to nothing while moving out.
        let length = p < 0.25 ? radius * 0.7 * p / 0.25 : radius * 0.7 * max(0, 1 - (p - 0.25) / 0.5)
        let inner = radius * 1.15 + radius * 0.9 * (1 - (1 - p) * (1 - p))
        context.opacity = p < 0.7 ? 1 : (1 - p) / 0.3
        for index in 0..<8 {
            let angle = Double(index) * .pi / 4 - .pi / 2
            let direction = CGPoint(x: cos(angle), y: sin(angle))
            var ray = Path()
            ray.move(to: CGPoint(x: center.x + direction.x * inner, y: center.y + direction.y * inner))
            ray.addLine(to: CGPoint(x: center.x + direction.x * (inner + length + 0.01), y: center.y + direction.y * (inner + length + 0.01)))
            context.stroke(ray, with: .color(Self.honey), style: StrokeStyle(lineWidth: max(1.5, size * 0.1), lineCap: .round))
        }
    }

    /// Small four-pointed stars pop up one after another around the gift and fade again.
    private func drawStars(in context: inout GraphicsContext, center: CGPoint, progress: Double) {
        for star in Self.stars {
            let local = (progress - star.delay) / 0.4
            guard local > 0, local < 1 else { continue }
            let scale = sin(local * .pi) * star.scale * size * 0.28
            let position = CGPoint(x: center.x + cos(star.angle) * star.distance * size,
                                   y: center.y + sin(star.angle) * star.distance * size)
            var starContext = context
            starContext.translateBy(x: position.x, y: position.y)
            starContext.rotate(by: .radians(local * 1.5))
            starContext.fill(Self.sparkle(radius: scale), with: .color(star.isHoney ? Self.honey : palette[2]))
        }
    }

    /// Confetti pops out of the seal and falls.
    private func drawConfetti(in context: inout GraphicsContext, center: CGPoint, time: TimeInterval) {
        let t = CGFloat(time)
        let gravity = size * 9
        context.opacity = min(1, 2 * (1 - time / kind.duration))
        for piece in Self.confetti {
            let speed = piece.speed * size
            let x = center.x + cos(piece.angle) * speed * t
            let y = center.y + sin(piece.angle) * speed * t + gravity * t * t / 2
            var pieceContext = context
            pieceContext.translateBy(x: x, y: y)
            pieceContext.rotate(by: .radians(piece.spin * t))
            let width = size * 0.18, height = size * 0.3
            pieceContext.fill(Path(roundedRect: CGRect(x: -width / 2, y: -height / 2, width: width, height: height), cornerRadius: width / 4),
                              with: .color(palette[piece.colorIndex]))
        }
    }

    private static func sparkle(radius: CGFloat) -> Path {
        var path = Path()
        let inner = radius * 0.28
        for index in 0..<8 {
            let angle = Double(index) * .pi / 4 - .pi / 2
            let r = index.isMultiple(of: 2) ? radius : inner
            let point = CGPoint(x: cos(angle) * r, y: sin(angle) * r)
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        path.closeSubpath()
        return path
    }

    // Fixed random layouts, so the animations look the same every time.

    private struct Star {
        let angle: Double, distance: CGFloat, delay: Double, scale: CGFloat, isHoney: Bool
    }

    private static let stars: [Star] = {
        var generator = SplitMix64(seed: 3)
        return (0..<7).map { index in
            Star(angle: Double(index) / 7 * 2 * .pi + .random(in: -0.3...0.3, using: &generator),
                 distance: .random(in: 0.9...1.6, using: &generator),
                 delay: Double(index) / 7 * 0.6,
                 scale: .random(in: 0.7...1.2, using: &generator),
                 isHoney: index.isMultiple(of: 2))
        }
    }()

    private struct ConfettiPiece {
        let angle: CGFloat, speed: CGFloat, spin: CGFloat, colorIndex: Int
    }

    private static let confetti: [ConfettiPiece] = {
        var generator = SplitMix64(seed: 7)
        return (0..<26).map { _ in
            // Mostly upwards, so it rises before it falls.
            ConfettiPiece(angle: .random(in: (-.pi * 0.95)...(-.pi * 0.05), using: &generator),
                          speed: .random(in: 2.5...6, using: &generator),
                          spin: .random(in: -10...10, using: &generator),
                          colorIndex: .random(in: 0..<4, using: &generator))
        }
    }()
}

/// A small seeded random number generator, so the effects look the same every time.
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

#Preview {
    @Previewable @State var status = GiftStatus.idea
    VStack(spacing: 40) {
        StatusIcon(status: status, size: 44)
        Picker("Status", selection: $status) {
            ForEach(GiftStatus.allCases) { Text($0.title).tag($0) }
        }
        .pickerStyle(.segmented)
    }
    .padding()
}
