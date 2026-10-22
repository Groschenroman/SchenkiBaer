import SwiftUI

/// The gift's photo, or its status icon when there is no photo.
struct GiftThumbnail: View {
    let gift: Gift
    var size: CGFloat = 48

    var body: some View {
        Group {
            if let image = gift.photoData.flatMap(UIImage.init(data:)) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: gift.status.systemImage)
                    .font(.title3)
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.tint.opacity(0.12))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        // Decorative: the row next to it already reads out the title and status.
        .accessibilityHidden(true)
    }
}
