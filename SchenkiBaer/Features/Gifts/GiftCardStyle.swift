import SwiftUI

extension View {
    /// The look of a gift's card or tile around its content: open gifts glow with their own soft gradient and a
    /// thin accent border; given ones are plain, sprinkled with faint confetti and little hearts. `isPlain`
    /// drops all of it, for a card squeezed by the status buttons.
    func giftCardStyle(for gift: Gift, isPlain: Bool = false) -> some View {
        modifier(GiftCardStyle(gift: gift, isPlain: isPlain))
    }
}

private struct GiftCardStyle: ViewModifier {
    let gift: Gift
    let isPlain: Bool

    static let cornerRadius: CGFloat = 18
    private static let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

    private var look: Look {
        if isPlain { return .plain }
        return gift.status == .given ? .given : .open
    }

    private enum Look { case open, given, plain }

    func body(content: Content) -> some View {
        content
            .background {
                switch look {
                case .open:
                    GiftHighlight(seed: gift.highlightSeed, cornerRadius: Self.cornerRadius)
                        .transition(.opacity)
                case .given:
                    GivenConfetti(seed: gift.highlightSeed)
                        .background(Color.cardBackground)
                        .transition(.opacity)
                case .plain:
                    Color.cardBackground
                }
            }
            .clipShape(Self.shape)
            // Over the photo or bear at the edge too.
            .overlay {
                if look == .open {
                    GiftHighlight.border(cornerRadius: Self.cornerRadius)
                }
            }
    }
}

/// Faint confetti and little hearts in greens, scattered the same way on a gift's card every time: given and
/// celebrated. Faint enough that the text on top keeps its contrast.
private struct GivenConfetti: View {
    let seed: UInt64
    @Environment(\.colorScheme) private var colorScheme

    /// One piece: where it lies, as fractions of the card's width and height, and how it's turned.
    private struct Piece {
        let x: CGFloat
        let y: CGFloat
        let angle: Angle
    }

    var body: some View {
        // Scattered up front: the canvas draws away from the main actor.
        let pieces = Self.pieces(seed: seed)
        let isDark = colorScheme == .dark
        Canvas { context, size in
            let colors: [Color] = isDark
                ? [Color(red: 0.36, green: 0.69, blue: 0.29), Color(red: 0.55, green: 0.80, blue: 0.40), Color(red: 0.91, green: 0.66, blue: 0.24)]
                : [Color(red: 0.49, green: 0.77, blue: 0.42), Color(red: 0.65, green: 0.87, blue: 0.55), Color(red: 0.91, green: 0.66, blue: 0.24)]
            context.opacity = isDark ? 0.3 : 0.28
            // About one piece per 40 × 40 points.
            let count = min(pieces.count, max(6, Int(size.width * size.height / 1600)))
            for (index, piece) in pieces.prefix(count).enumerated() {
                let color = colors[index % 5 == 4 ? 2 : index % 2]
                var drawing = context
                drawing.translateBy(x: piece.x * size.width, y: piece.y * size.height)
                drawing.rotate(by: piece.angle)
                switch index % 3 {
                case 0:
                    drawing.fill(Self.heart(size: 7), with: .color(color))
                case 1:
                    drawing.fill(Path(roundedRect: CGRect(x: -1.5, y: -4, width: 3, height: 8), cornerRadius: 1.5), with: .color(color))
                default:
                    drawing.fill(Path(ellipseIn: CGRect(x: -2.5, y: -2.5, width: 5, height: 5)), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private static func pieces(seed: UInt64) -> [Piece] {
        var random = SplitMix64(seed: seed)
        func unit() -> CGFloat { CGFloat(random.next() % 10_000) / 10_000 }
        return (0..<80).map { _ in Piece(x: unit(), y: unit(), angle: .degrees(Double(unit()) * 360)) }
    }

    private static func heart(size: CGFloat) -> Path {
        var path = Path()
        let s = size / 2
        path.move(to: CGPoint(x: 0, y: s))
        path.addCurve(to: CGPoint(x: -s, y: -s * 0.3), control1: CGPoint(x: -s * 0.6, y: s * 0.5), control2: CGPoint(x: -s, y: s * 0.1))
        path.addCurve(to: CGPoint(x: 0, y: -s * 0.4), control1: CGPoint(x: -s, y: -s), control2: CGPoint(x: -s * 0.2, y: -s))
        path.addCurve(to: CGPoint(x: s, y: -s * 0.3), control1: CGPoint(x: s * 0.2, y: -s), control2: CGPoint(x: s, y: -s))
        path.addCurve(to: CGPoint(x: 0, y: s), control1: CGPoint(x: s, y: s * 0.1), control2: CGPoint(x: s * 0.6, y: s * 0.5))
        path.closeSubpath()
        return path
    }
}
