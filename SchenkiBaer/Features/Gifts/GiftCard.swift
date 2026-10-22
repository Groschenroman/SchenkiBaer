import SwiftData
import SwiftUI

/// A gift in the gift list: the row with its photo or status icon, on a card of its own.
struct GiftCard: View {
    let gift: Gift
    /// Single-line texts and no price, for when the status buttons squeeze the card.
    var isCompact = false

    var body: some View {
        GiftRow(gift: gift, isCompact: isCompact)
            .padding(12)
            .background(Color.cardBackground, in: .rect(cornerRadius: 18, style: .continuous))
    }
}

/// The top of the page of a gift without a photo: its status icon, large, on fur.
struct GiftHeader: View {
    let gift: Gift

    var body: some View {
        FurBackground()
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

/// Warm bear brown with a violet shimmer, like light gleaming on grizzly fur.
struct FurBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Color.fur, Color.fur.mix(with: .accentColor, by: 0.35)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            // A soft diagonal sheen across the middle.
            LinearGradient(
                stops: [
                    .init(color: .white.opacity(0), location: 0.3),
                    .init(color: .white.opacity(0.14), location: 0.5),
                    .init(color: .white.opacity(0), location: 0.7),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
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
