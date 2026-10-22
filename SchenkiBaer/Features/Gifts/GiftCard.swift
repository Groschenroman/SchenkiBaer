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

/// The gift's photo, filling the space, or the fur header with its status icon when there is no photo.
/// Status changes animate the icon; a gift that becomes "Verschenkt" gets a burst of confetti.
struct GiftHeader: View {
    let gift: Gift
    @State private var celebrations = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if let image = gift.photoData.flatMap(UIImage.init(data:)) {
                Color.clear
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
            } else {
                FurBackground()
                    .overlay {
                        Image(systemName: gift.status.systemImage)
                            .font(.system(size: 44, weight: .semibold))
                            .foregroundStyle(.tint)
                            .contentTransition(.symbolEffect(.replace))
                            .symbolEffect(.bounce, value: gift.status)
                    }
            }
        }
        .overlay {
            if !reduceMotion {
                ConfettiBurst(trigger: celebrations)
            }
        }
        .frame(maxWidth: .infinity)
        .clipped()
        // The status picker on the gift's page changes the status without an animation.
        .animation(.snappy, value: gift.status)
        .onChange(of: gift.status) { _, status in
            if status == .given {
                celebrations += 1
            }
        }
        .sensoryFeedback(trigger: gift.status) { _, status in
            status == .given ? .success : .selection
        }
        // Decorative: the title and status are shown as text.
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
