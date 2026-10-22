import SwiftUI

/// A short burst of confetti in the app's warm colors, popping from the middle each time `trigger` changes.
struct ConfettiBurst: View {
    let trigger: Int
    @State private var start: Date?

    private static let duration: TimeInterval = 1.4
    private static let gravity: CGFloat = 420
    private static let pieces: [Piece] = {
        var generator = SplitMix64(seed: 7)
        return (0..<48).map { _ in Piece(using: &generator) }
    }()

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { timeline in
            Canvas { context, size in
                guard let start else { return }
                let time = timeline.date.timeIntervalSince(start)
                guard time < Self.duration else { return }
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                // Fully visible at first, then fading out over the last half.
                let opacity = min(1, 2 * (1 - time / Self.duration))
                for piece in Self.pieces {
                    let t = CGFloat(time)
                    let x = center.x + cos(piece.angle) * piece.speed * t
                    let y = center.y + sin(piece.angle) * piece.speed * t + Self.gravity * t * t / 2
                    var pieceContext = context
                    pieceContext.opacity = opacity
                    pieceContext.translateBy(x: x, y: y)
                    pieceContext.rotate(by: .radians(piece.spin * t))
                    let rect = CGRect(x: -piece.size.width / 2, y: -piece.size.height / 2, width: piece.size.width, height: piece.size.height)
                    pieceContext.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(piece.color))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) {
            start = .now
            Task {
                try? await Task.sleep(for: .seconds(Self.duration))
                start = nil
            }
        }
    }

    private struct Piece {
        static let colors: [Color] = [
            .accentColor,
            .fur,
            Color(red: 0.91, green: 0.66, blue: 0.24), // honey
            Color(red: 0.98, green: 0.93, blue: 0.85), // cream
        ]

        let angle: CGFloat
        let speed: CGFloat
        let spin: CGFloat
        let size: CGSize
        let color: Color

        init(using generator: inout SplitMix64) {
            angle = .random(in: 0...(2 * .pi), using: &generator)
            speed = .random(in: 60...220, using: &generator)
            spin = .random(in: -9...9, using: &generator)
            size = CGSize(width: .random(in: 5...8, using: &generator), height: .random(in: 8...13, using: &generator))
            color = Self.colors.randomElement(using: &generator)!
        }
    }
}

/// A small seeded random number generator, so the confetti looks the same every time.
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
    @Previewable @State var trigger = 0
    ConfettiBurst(trigger: trigger)
        .frame(width: 360, height: 160)
        .background(FurBackground())
        .onTapGesture { trigger += 1 }
}
