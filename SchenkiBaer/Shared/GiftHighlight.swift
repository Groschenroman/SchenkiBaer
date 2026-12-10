import SwiftUI

/// The soft background that sets gifts not given yet apart from given ones: two tints from the app's warm
/// palette, flowing into the card's color; `border(cornerRadius:)` adds a thin border in the accent color.
/// Each gift has its own mix, the same every time, picked by `seed`.
struct GiftHighlight: View {
    let seed: UInt64
    var cornerRadius: CGFloat = 18
    @Environment(\.colorScheme) private var colorScheme

    /// Violet, rose, apricot, honey, lavender and fur: light-mode and dark-mode tint. The dark ones are deep, so
    /// the gray text on the card keeps a contrast above 4.5:1.
    private static let palette: [(light: Int, dark: Int)] = [
        (0xB89CF2, 0x6A45C0),
        (0xF4A9C4, 0x9A2F5E),
        (0xF7C59F, 0x9A5A25),
        (0xF5D77A, 0x8A6A10),
        (0xD6C3F7, 0x5A40A0),
        (0xD9B38C, 0x7A4A28),
    ]

    var body: some View {
        let mix = Self.mix(for: seed)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        MeshGradient(width: 3, height: 3, points: mix.points, colors: mix.slots.map(color))
            .background(Color.cardBackground)
            .clipShape(shape)
    }

    /// The thin accent border, drawn over whatever the card shows, so it also runs around a photo at its edge.
    static func border(cornerRadius: CGFloat) -> some View {
        Border(cornerRadius: cornerRadius)
    }

    private struct Border: View {
        let cornerRadius: CGFloat
        @Environment(\.colorScheme) private var colorScheme

        var body: some View {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.accentColor.opacity(colorScheme == .dark ? 0.35 : 0.25), lineWidth: 1)
        }
    }

    /// The tint in one of the mesh's nine points, or the card's own color when `nil`.
    private func color(_ slot: Int?) -> Color {
        guard let slot else { return Color.cardBackground.opacity(0) }
        let tint = Self.palette[slot]
        let hex = colorScheme == .dark ? tint.dark : tint.light
        return Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
            .opacity(colorScheme == .dark ? 0.32 : 0.3)
    }

    /// Which tint goes to which of the 3×3 mesh points, and the points themselves with the middle one moved a
    /// little, so the colors don't flow in a straight line.
    static func mix(for seed: UInt64) -> (slots: [Int?], points: [SIMD2<Float>]) {
        var random = SplitMix64(seed: seed)
        let first = Int(random.next() % UInt64(palette.count))
        let second = (first + 1 + Int(random.next() % UInt64(palette.count - 1))) % palette.count
        // Only along the top and the right edge, behind the title and the price: the gray status line at the
        // bottom left stays on the card's plain color, where it reads well. The two tints don't touch.
        let spots = [0, 1, 2, 5, 8]
        let start = Int(random.next() % 3)
        let gap = 2 + Int(random.next() % UInt64(spots.count - start - 2))
        var slots = [Int?](repeating: nil, count: 9)
        slots[spots[start]] = first
        slots[spots[start + gap]] = second
        func jitter() -> Float { Float(random.next() % 1000) / 1000 * 0.3 - 0.15 }
        let points: [SIMD2<Float>] = [
            [0, 0], [0.5, 0], [1, 0],
            [0, 0.5], [0.5 + jitter(), 0.5 + jitter()], [1, 0.5],
            [0, 1], [0.5, 1], [1, 1],
        ]
        return (slots, points)
    }
}

extension Gift {
    /// The same for a gift on every launch, unlike its identifier's hash: the moment it was added.
    var highlightSeed: UInt64 {
        UInt64(bitPattern: Int64(createdAt.timeIntervalSinceReferenceDate * 1000))
    }
}
