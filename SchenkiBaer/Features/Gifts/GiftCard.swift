import SwiftData
import SwiftUI

/// A gift in the gift list: the row with its photo or status icon, on a card of its own.
struct GiftCard: View {
    let gift: Gift
    /// Single-line texts and no price, for when the status buttons squeeze the card.
    var isCompact = false

    var body: some View {
        GiftRow(gift: gift, isCompact: isCompact)
            .card()
    }
}

/// The top of the page of a gift without a photo: its status icon, large, on its status's color.
struct GiftHeader: View {
    let gift: Gift

    var body: some View {
        StatusBackground(status: gift.status)
            .clipShape(.rect(cornerRadius: 22, style: .continuous))
            // Not clipped, so the icon's animations can spill out around it.
            .overlay {
                StatusIcon(status: gift.status, size: 44)
            }
            .frame(maxWidth: .infinity)
            // Decorative: the status is shown as text below.
            .accessibilityHidden(true)
    }
}

/// The background behind a gift's status icon when it has no photo: a soft gradient in the status's color,
/// darker at the bottom left and brighter at the top right. Light in light mode and deep in dark mode, so the
/// violet icon stands out on each.
struct StatusBackground: View {
    let status: GiftStatus

    var body: some View {
        let colors = Self.colors(for: status)
        LinearGradient(colors: [colors.darker, colors.brighter], startPoint: .bottomLeading, endPoint: .topTrailing)
            .animation(.easeInOut(duration: 0.4), value: status)
    }

    private static func colors(for status: GiftStatus) -> (darker: Color, brighter: Color) {
        switch status {
        case .idea:
            (Color(light: 0xF2D060, dark: 0x4A3008), Color(light: 0xFCEBA8, dark: 0x684610))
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
