import SwiftUI

/// The lively bear above a title: the label for screens that have nothing to show yet.
struct BearLabel: View {
    let title: Text
    let scene: LivelyBear.Scene
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 16) {
            LivelyBear(scene: scene)
                // Smaller at very large text sizes, so the text and button still fit.
                .frame(height: dynamicTypeSize.isAccessibilitySize ? 110 : 180)
            title
                .font(.title2.bold())
        }
    }
}

#Preview {
    ContentUnavailableView {
        BearLabel(title: Text("Noch keine Geschenkideen"), scene: .gifts)
    } description: {
        Text("Halte Ideen fest, sobald sie dir einfallen.")
    }
}
