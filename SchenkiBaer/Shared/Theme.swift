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
