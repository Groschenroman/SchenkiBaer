import SwiftUI

/// The person's photo, or their initials on their own color when there is no photo.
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
                    .foregroundStyle(AvatarColors(hue: person.avatarHue ?? 0.75).initials)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        let colors = AvatarColors(hue: person.avatarHue ?? 0.75)
                        LinearGradient(colors: [colors.darker, colors.brighter], startPoint: .bottomTrailing, endPoint: .topLeading)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        // Decorative: the name is always shown next to it, and initials read out as single letters.
        .accessibilityHidden(true)
    }
}

/// An avatar's colors for its hue, like the gifts' status colors: a gradient, darker at the bottom right, pale in
/// light mode and deep in dark mode, with the initials in a strong shade of the same hue.
private struct AvatarColors {
    let darker: Color
    let brighter: Color
    let initials: Color

    init(hue: Double) {
        // Skips the yellow greens, which turn olive in the deep dark mode shades: the hues around them close up.
        let gap = (start: 0.13, width: 0.1)
        let hue = hue * (1 - gap.width)
        let shown = hue < gap.start ? hue : hue + gap.width
        func color(_ saturation: CGFloat, _ brightness: CGFloat) -> UIColor {
            UIColor(hue: shown, saturation: saturation, brightness: brightness, alpha: 1)
        }
        darker = Color(light: color(0.45, 0.88), dark: color(0.7, 0.28))
        brighter = Color(light: color(0.28, 0.98), dark: color(0.65, 0.42))
        initials = Color(light: color(0.8, 0.42), dark: color(0.3, 0.97))
    }
}
