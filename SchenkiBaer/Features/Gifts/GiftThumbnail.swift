import SwiftUI

/// The gift's photo, or its status icon on its status's color when there is no photo.
struct GiftThumbnail: View {
    let gift: Gift
    var size: CGFloat = 48

    var body: some View {
        if let image = gift.photoData.flatMap(UIImage.init(data:)) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(.rect(cornerRadius: 10))
                // Decorative: the row next to it already reads out the title and status.
                .accessibilityHidden(true)
        } else {
            StatusBackground(status: gift.status)
                .frame(width: size, height: size)
                .clipShape(.rect(cornerRadius: 10))
                // Not clipped, so the icon's animations can spill out around it.
                .overlay {
                    StatusIcon(status: gift.status, size: size * 0.42)
                }
                .accessibilityHidden(true)
        }
    }
}
