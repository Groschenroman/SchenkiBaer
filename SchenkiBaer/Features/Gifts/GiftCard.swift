import SwiftData
import SwiftUI

/// A gift in the gift list, on a card of its own: its photo, or the bear in its status's pose, along the
/// whole left edge, and the row's texts beside it.
struct GiftCard: View {
    let gift: Gift
    /// Single-line texts and no price, for when the status buttons squeeze the card.
    var isCompact = false

    /// How wide the photo or bear is; it's as high as the card.
    private static let thumbnailWidth: CGFloat = 84
    private static let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

    var body: some View {
        // Only the background changes with the status, so the row keeps its identity and the status icon's
        // animation plays out.
        HStack(spacing: 0) {
            GiftThumbnail(gift: gift, size: nil)
                .frame(width: Self.thumbnailWidth)
                .frame(maxHeight: .infinity)
            GiftRow(gift: gift, isCompact: isCompact, showsThumbnail: false)
                .padding(12)
        }
        // As high as the texts need; the thumbnail stretches to it.
        .fixedSize(horizontal: false, vertical: true)
        .background {
            // Plain while squeezed by the status buttons too: the status line then moves into the tints.
            if isHighlighted {
                // Not given yet: a soft gradient of its own, so the open gifts stand out.
                GiftHighlight(seed: gift.highlightSeed)
                    .transition(.opacity)
            } else {
                Self.shape.fill(Color.cardBackground)
            }
        }
        .clipShape(Self.shape)
        // The highlight's border goes around the thumbnail too.
        .overlay {
            if isHighlighted {
                GiftHighlight.border(cornerRadius: 18)
                    .transition(.opacity)
            }
        }
    }

    private var isHighlighted: Bool { gift.status != .given && !isCompact }
}

/// The top of the page of a gift without a photo: the whole bear in its status's pose, on its status's color.
struct GiftHeader: View {
    let gift: Gift

    var body: some View {
        StatusBear(status: gift.status)
            .frame(maxWidth: .infinity)
            .background(StatusBackground(status: gift.status))
            .clipShape(.rect(cornerRadius: 22, style: .continuous))
            // Decorative: the status is shown as text below.
            .accessibilityHidden(true)
    }
}

/// The background behind a gift's status icon when it has no photo: a soft gradient in the status's color,
/// darker at the bottom right and brighter at the top left. Light in light mode and deep in dark mode, so the
/// violet icon stands out on each.
struct StatusBackground: View {
    let status: GiftStatus

    var body: some View {
        let colors = Self.colors(for: status)
        LinearGradient(colors: [colors.darker, colors.brighter], startPoint: .bottomTrailing, endPoint: .topLeading)
            .animation(.easeInOut(duration: 0.4), value: status)
    }

    private static func colors(for status: GiftStatus) -> (darker: Color, brighter: Color) {
        switch status {
        case .idea:
            (Color(light: 0xF5C842, dark: 0x4D3C00), Color(light: 0xFFE68A, dark: 0x665400))
        case .ordered:
            (Color(light: 0xF4A9C4, dark: 0x4A1630), Color(light: 0xFBD3E2, dark: 0x7A2950))
        case .inProgress:
            (Color(light: 0xC9A8F2, dark: 0x351A5C), Color(light: 0xE6D6FB, dark: 0x56318C))
        case .ready:
            (Color(light: 0x86DDD0, dark: 0x0B3D38), Color(light: 0xC2F1EA, dark: 0x115650))
        case .given:
            (Color(light: 0xA6DE8C, dark: 0x173C10), Color(light: 0xD3F2C4, dark: 0x245819))
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 10) {
            ForEach(PreviewData.gifts) { GiftCard(gift: $0) }
        }
        .padding()
    }
    .background(Color.appBackground)
    .modelContainer(PreviewData.container)
}
