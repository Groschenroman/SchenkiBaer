import SwiftData
import SwiftUI

struct GiftRow: View {
    let gift: Gift
    /// Off on a person's page, where the recipient is obvious.
    var showsRecipient = true
    /// Single-line texts and no price, for when the status buttons squeeze the row.
    var isCompact = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 12) {
            GiftThumbnail(gift: gift)

            VStack(alignment: .leading, spacing: 2) {
                Text(gift.title)
                    .font(.headline)
                    .lineLimit(isCompact ? 1 : nil)
                if let details {
                    Text(details)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .accessibilityLabel(details.replacingOccurrences(of: " · ", with: ", "))
                }
                // Without a photo the thumbnail shows the status icon; with one, it goes next to the status.
                HStack(spacing: 4) {
                    if gift.photoData != nil {
                        Image(systemName: gift.status.systemImage)
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                    }
                    Text(gift.status.title)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .font(.caption)
                if dynamicTypeSize.isAccessibilitySize {
                    // At very large text sizes the price would squeeze the title, so it moves below.
                    price
                }
            }

            Spacer(minLength: 0)

            if !dynamicTypeSize.isAccessibilitySize {
                price
            }
        }
    }

    @ViewBuilder
    private var price: some View {
        if !isCompact, let price = gift.price {
            Text(price, format: .currency(code: "EUR"))
                .font(.subheadline)
                .monospacedDigit()
        }
    }

    private var details: String? {
        let parts = [showsRecipient ? gift.recipient?.name : nil, gift.occasionText].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

#Preview {
    List {
        ForEach(PreviewData.gifts) { GiftRow(gift: $0) }
    }
    .modelContainer(PreviewData.container)
}
