import SwiftData
import SwiftUI

/// A gift in the gift list: its photo on top, or a shimmering fur-colored header with the status icon.
struct GiftCard: View {
    let gift: Gift
    /// Single-line texts, for when the status buttons squeeze the card.
    var isCompact = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GiftHeader(gift: gift)
                .frame(height: 140)

            VStack(alignment: .leading, spacing: 6) {
                Text(gift.title)
                    .font(.title3.bold())
                    .lineLimit(isCompact ? 1 : 2)
                if let details {
                    Text(details)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .accessibilityLabel(details.replacingOccurrences(of: " · ", with: ", "))
                }
                // At very large text sizes the price would squeeze the status, so it moves below.
                if dynamicTypeSize.isAccessibilitySize {
                    StatusChip(status: gift.status)
                    price
                } else {
                    HStack {
                        StatusChip(status: gift.status)
                        Spacer(minLength: 8)
                        price
                    }
                }
            }
            .padding(14)
        }
        .background(Color.cardBackground)
        .clipShape(.rect(cornerRadius: 22, style: .continuous))
    }

    @ViewBuilder
    private var price: some View {
        if let price = gift.price {
            Text(price, format: .currency(code: "EUR"))
                .font(.headline)
                .monospacedDigit()
        }
    }

    private var details: String? {
        let parts = [gift.recipient?.name, gift.occasionText].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

/// The gift's photo, filling the space, or the fur header with its status icon when there is no photo.
struct GiftHeader: View {
    let gift: Gift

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
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .clipped()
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

/// The status as a small tinted capsule.
struct StatusChip: View {
    let status: GiftStatus

    var body: some View {
        Label {
            Text(status.title)
        } icon: {
            Image(systemName: status.systemImage)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.tint.opacity(0.14), in: .capsule)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            ForEach(PreviewData.gifts) { GiftCard(gift: $0) }
        }
        .padding()
    }
    .background(Color.appBackground)
    .modelContainer(PreviewData.container)
}
