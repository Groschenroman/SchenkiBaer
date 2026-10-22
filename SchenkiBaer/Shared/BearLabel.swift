import SwiftUI

/// The bear holding a present, above a title: the label for screens that have nothing to show yet.
struct BearLabel: View {
    let title: Text
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 16) {
            Image(.bear)
                .resizable()
                .scaledToFit()
                // Smaller at very large text sizes, so the text and button still fit.
                .frame(height: dynamicTypeSize.isAccessibilitySize ? 110 : 180)
                .accessibilityHidden(true)
            title
                .font(.title2.bold())
        }
    }
}

#Preview {
    ContentUnavailableView {
        BearLabel(title: Text("Noch keine Geschenkideen"))
    } description: {
        Text("Halte Ideen fest, sobald sie dir einfallen.")
    }
}
