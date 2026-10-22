import SwiftUI

/// The person's photo, or their initials when there is no photo.
struct PersonAvatar: View {
    let person: Person
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let image = person.photoData.flatMap(UIImage.init(data:)) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(person.initials)
                    .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.tint.opacity(0.12))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        // Decorative: the name is always shown next to it, and initials read out as single letters.
        .accessibilityHidden(true)
    }
}
