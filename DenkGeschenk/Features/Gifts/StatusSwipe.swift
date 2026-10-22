import SwiftUI

/// Swiping a gift in the list to the right reveals round buttons for its other statuses.
enum StatusSwipe {
    enum Action: Equatable {
        case reveal
        case hide
    }

    /// What a finished drag on a row means. Only clearly horizontal drags count, so scrolling keeps working.
    static func action(for translation: CGSize, isRevealed: Bool) -> Action? {
        guard abs(translation.width) > abs(translation.height) * 1.5 else { return nil }
        if !isRevealed, translation.width > 50 { return .reveal }
        if isRevealed, translation.width < -30 { return .hide }
        return nil
    }
}

/// One round button per status other than `current`.
struct StatusSwipeButtons: View {
    let current: GiftStatus
    let onSelect: (GiftStatus) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(GiftStatus.allCases.filter { $0 != current }) { status in
                Button {
                    onSelect(status)
                } label: {
                    Image(systemName: status.systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.tint, in: Circle())
                }
                // Borderless, so each button gets its own taps instead of the whole row.
                .buttonStyle(.borderless)
                .accessibilityLabel(Text(status.title))
            }
        }
    }
}

#Preview {
    StatusSwipeButtons(current: .idea) { _ in }
        .padding()
}
