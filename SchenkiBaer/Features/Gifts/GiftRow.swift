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
    /// One line less: the status follows the recipient and occasion on one line, as on given gifts' cards.
    var mergesStatusLine = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 12) {
            if showsThumbnail {
                GiftThumbnail(gift: gift)
            }

            VStack(alignment: .leading, spacing: 2) {
                gift.listTitle
                    .font(.headline)
                    .lineLimit(isCompact ? 1 : nil)
                if mergesStatusLine {
                    GiftStatusLine(gift: gift, details: details)
                        .font(.subheadline)
                } else {
                    if let details {
                        Text(details)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                            .accessibilityLabel(details.replacingOccurrences(of: " · ", with: ", "))
                    }
                    // Squeezed, the date would be cut down to a lone "…".
                    GiftStatusLine(gift: gift, showsDate: !isCompact)
                        .font(.caption)
                }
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

    /// For all pieces together.
    @ViewBuilder
    private var price: some View {
        if !isCompact {
            GiftPrice(gift: gift)
        }
    }

    private var details: String? {
        gift.listDetails(showsRecipient: showsRecipient)
    }
}

/// "Idee", its icon, and for gifts not given yet the date ahead: "Idee 💡 · 14. März". Given gifts keep the day
/// they were given on their page; the list only shows what's ahead. With `details`, they follow on the same
/// line, shortened first when it's too long: "Verschenkt ✓ · Anna Schmidt · Weihnachten".
struct GiftStatusLine: View {
    let gift: Gift
    var details: String?
    var showsDate = true
    @ScaledMetric(relativeTo: .caption) private var iconSize: CGFloat = 11
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        parts
            // A little stronger than the secondary gray: the line is the card's smallest text, and the thin
            // strokes of its digits would otherwise fade into the background.
            .foregroundStyle(Color.primary.opacity(0.8))
            // One element, read as "Bestellt, 2. Nov. 2027", as it was when status and date were one text.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: spokenText))
            .accessibilityAddTraits(.isStaticText)
    }

    @ViewBuilder
    private var parts: some View {
        if dynamicTypeSize.isAccessibilitySize {
            // One text that wraps: on one line, each part would be cut down to a few letters.
            wrappingText
        } else {
            singleLine
        }
    }

    /// The status, its icon (animated when the status changes), the date and the details on one line.
    private var singleLine: some View {
        HStack(spacing: 4) {
            Text(gift.status.title)
                .layoutPriority(1)
            StatusIcon(status: gift.status, size: iconSize)
            if let date {
                Text(verbatim: "· \(date)")
                    .layoutPriority(1)
            }
            if let details {
                Text(verbatim: "· \(details)")
            }
        }
        .lineLimit(1)
    }

    /// The same as one text, with the icon still.
    private var wrappingText: Text {
        var text = Text(gift.status.title) + Text(verbatim: " ")
            + Text(Image(systemName: gift.status.systemImage)).foregroundStyle(.tint).fontWeight(.semibold)
        if let date { text = text + Text(verbatim: " · \(date)") }
        if let details { text = text + Text(verbatim: " · \(details)") }
        return text
    }

    private var date: String? {
        guard showsDate, gift.status != .given, let due = gift.due() else { return nil }
        return due.shortText()
    }

    private var spokenText: String {
        var parts = [String(localized: gift.status.title)]
        if let date { parts.append(date) }
        if let details { parts.append(details.replacingOccurrences(of: " · ", with: ", ")) }
        return parts.joined(separator: ", ")
    }
}

/// The price of all pieces together, if there is one.
struct GiftPrice: View {
    let gift: Gift

    var body: some View {
        if let price = gift.totalPrice {
            Text(price, format: .currency(code: "EUR"))
                .font(.subheadline)
                .monospacedDigit()
        }
    }
}

extension Gift {
    /// The title, with the number of pieces in front when there are several: "3× Socken".
    var listTitle: Text {
        if let quantity, quantity > 1 {
            Text(verbatim: "\(quantity)× ").foregroundStyle(.secondary) + Text(title)
        } else {
            Text(title)
        }
    }

    /// "Anna Schmidt · Weihnachten", leaving out the recipients where they're obvious.
    func listDetails(showsRecipient: Bool = true) -> String? {
        let parts = [showsRecipient ? recipientNames : nil, occasionText].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

#Preview {
    List {
        ForEach(PreviewData.gifts) { GiftRow(gift: $0) }
    }
    .modelContainer(PreviewData.container)
}
