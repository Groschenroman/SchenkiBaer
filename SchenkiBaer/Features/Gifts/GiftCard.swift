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
            (Color(light: 0xEBD58A, dark: 0x3D2C10), Color(light: 0xF8EBB8, dark: 0x5E4519))
        case .ordered:
            (Color(light: 0xEDBFD0, dark: 0x3B1D2A), Color(light: 0xF8DCE6, dark: 0x5A2E40))
        case .inProgress:
            (Color(light: 0xD3C0EE, dark: 0x2C1E40), Color(light: 0xE9DEF7, dark: 0x45305F))
        case .ready:
            (Color(light: 0xB0E2DB, dark: 0x133331), Color(light: 0xD4F1ED, dark: 0x1F4E4A))
        case .given:
            (Color(light: 0xC0E2B0, dark: 0x1D3117), Color(light: 0xDDF0D4, dark: 0x2E4A24))
        }
    }
}

private extension Color {
    /// A color for light and one for dark mode, each as 0xRRGGBB.
    init(light: Int, dark: Int) {
        func uiColor(_ hex: Int) -> UIColor {
            UIColor(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? uiColor(dark) : uiColor(light) })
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
