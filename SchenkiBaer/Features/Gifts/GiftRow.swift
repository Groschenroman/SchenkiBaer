import SwiftData
import SwiftUI

struct GiftRow: View {
    let gift: Gift
    /// Off on a person's page, where the recipients are obvious.
    var showsRecipient = true
    /// Single-line texts and no price, for when the status buttons squeeze the row.
    var isCompact = false
    /// Off on a card, which shows the photo or the bear itself, along its whole left edge.
    var showsThumbnail = true
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var statusIconSize: CGFloat = 11

    var body: some View {
        HStack(spacing: 12) {
            if showsThumbnail {
                GiftThumbnail(gift: gift)
            }

            VStack(alignment: .leading, spacing: 2) {
                title
                    .font(.headline)
                    .lineLimit(isCompact ? 1 : nil)
                if let details {
                    Text(details)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .accessibilityLabel(details.replacingOccurrences(of: " · ", with: ", "))
                }
                // Without a photo the thumbnail shows the status in the bear's pose; with one, the icon goes next to the status.
                HStack(spacing: 4) {
                    if gift.photoData != nil {
                        StatusIcon(status: gift.status, size: statusIconSize)
                    }
                    statusAndDate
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

    /// "Idee · 14. März". Given gifts keep the day they were given on their page; the card only shows what's
    /// ahead.
    private var statusAndDate: Text {
        if gift.status != .given, let due = gift.due() {
            Text(gift.status.title) + Text(verbatim: " · \(due.shortText())")
        } else {
            Text(gift.status.title)
        }
    }

    /// The title, with the number of pieces in front when there are several: "3× Socken".
    private var title: Text {
        if let quantity = gift.quantity, quantity > 1 {
            Text(verbatim: "\(quantity)× ").foregroundStyle(.secondary) + Text(gift.title)
        } else {
            Text(gift.title)
        }
    }

    /// For all pieces together.
    @ViewBuilder
    private var price: some View {
        if !isCompact, let price = gift.totalPrice {
            Text(price, format: .currency(code: "EUR"))
                .font(.subheadline)
                .monospacedDigit()
        }
    }

    private var details: String? {
        let parts = [showsRecipient ? gift.recipientNames : nil, gift.occasionText].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

#Preview {
    List {
        ForEach(PreviewData.gifts) { GiftRow(gift: $0) }
    }
    .modelContainer(PreviewData.container)
}
