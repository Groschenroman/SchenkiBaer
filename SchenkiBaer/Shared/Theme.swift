import SwiftUI

extension View {
    /// Warm, bear-brown backgrounds for a list or form instead of the system grays.
    func warmListBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .listRowBackground(Color.cardBackground)
    }
}
