import SwiftUI

extension View {
    /// Warm, bear-brown backgrounds for a list or form instead of the system grays.
    func warmListBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .listRowBackground(Color.cardBackground)
    }

    /// A list entry on a card of its own, like the gifts and people in the overviews.
    func card() -> some View {
        padding(12)
            .background(Color.cardBackground, in: .rect(cornerRadius: 18, style: .continuous))
    }

    /// A list row holding a card: see-through and without separator, with space between the cards.
    /// Use with `.listStyle(.plain)`.
    func cardRow() -> some View {
        listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
    }
}

extension Color {
    /// A color for light and one for dark mode, each as 0xRRGGBB.
    init(light: Int, dark: Int) {
        func uiColor(_ hex: Int) -> UIColor {
            UIColor(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        self.init(light: uiColor(light), dark: uiColor(dark))
    }

    /// A color for light and one for dark mode.
    init(light: UIColor, dark: UIColor) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }
}
