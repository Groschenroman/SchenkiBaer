import SwiftUI

/// The gift's photo, or the bear in its status's pose on its status's color when there is no photo.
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
            // The bear's upper body in its status's pose, on its status's color.
            StatusBear(status: gift.status, framing: .upperBody)
                .frame(width: size, height: size)
                .background(StatusBackground(status: gift.status))
                .clipShape(.rect(cornerRadius: 10))
                .accessibilityHidden(true)
        }
    }
}
