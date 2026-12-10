import SwiftData
import SwiftUI

/// A gift in the gift list, on a card of its own: its photo, or the bear in its status's pose, along the
/// whole left edge, and the row's texts beside it. Given gifts take less room: a narrower picture and one line
/// less, on a background of faint confetti (see `giftCardStyle`).
struct GiftCard: View {
    let gift: Gift
    /// Single-line texts and no price, for when the status buttons squeeze the card.
    var isCompact = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isGiven: Bool { gift.status == .given && !isCompact }

    var body: some View {
        // Only the background changes with the status, so the row keeps its identity and the status icon's
        // animation plays out.
        HStack(spacing: 0) {
            // At the largest text sizes the card grows tall: the whole bear stands in the middle of the strip.
            GiftThumbnail(gift: gift, size: nil, bearFraming: dynamicTypeSize.isAccessibilitySize ? .wholeCentered : .upperBody)
                .frame(width: isGiven ? 64 : 84)
                .frame(maxHeight: .infinity)
            GiftRow(
                gift: gift,
                isCompact: isCompact,
                showsThumbnail: false,
                // At the largest text sizes, the names would be cut down to a lone "…" behind the status.
                mergesStatusLine: isGiven && !dynamicTypeSize.isAccessibilitySize
            )
            .padding(12)
        }
        // As high as the texts need; the thumbnail stretches to it.
        .fixedSize(horizontal: false, vertical: true)
        .giftCardStyle(for: gift, isPlain: isCompact)
    }
}

/// A gift in the gift list's grid: its photo or the bear on top, the texts below. Given gifts have one line
/// less; their picture stays as high as the others', as the tiles in a row are as high as each other anyway.
struct GiftTile: View {
    let gift: Gift
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isGiven: Bool { gift.status == .given && !dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GiftThumbnail(gift: gift, size: nil)
                .aspectRatio(1.15, contentMode: .fit)
            VStack(alignment: .leading, spacing: 3) {
                gift.listTitle
                    .font(.headline)
                    .lineLimit(2)
                if !isGiven, let details = gift.listDetails() {
                    Text(details)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                GiftStatusLine(gift: gift, details: isGiven ? gift.listDetails() : nil)
                    .font(.caption)
                GiftPrice(gift: gift)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            Spacer(minLength: 0)
        }
        .giftCardStyle(for: gift)
    }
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
            // Honey gold, warm in both modes: a deep yellow turns olive in the dark.
            (Color(light: 0xE8A317, dark: 0x5C3D00), Color(light: 0xF9D77E, dark: 0x8A5E0A))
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
