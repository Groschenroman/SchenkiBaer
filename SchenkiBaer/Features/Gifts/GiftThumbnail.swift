import SwiftUI

/// The gift's photo, or the bear in its status's pose on its status's color when there is no photo.
struct GiftThumbnail: View {
    let gift: Gift
    /// A square of this size with rounded corners; `nil` fills the space it's given, edge to edge, as at the
    /// left of a card, whose corners round it.
    var size: CGFloat? = 48
    /// How the bear is framed when there's no photo.
    var bearFraming = StatusBear.Framing.upperBody

    var body: some View {
        content
            .frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size == nil ? 0 : 10))
            // Decorative: the row next to it already reads out the title and status.
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        if let image = gift.photoData.flatMap(UIImage.init(data:)) {
            // Filling the frame whatever its shape, cut to it.
            Color.clear
                .overlay {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
        } else {
            // The bear's upper body in its status's pose, on its status's color.
            StatusBear(status: gift.status, framing: bearFraming)
                .background(StatusBackground(status: gift.status))
        }
    }
}
