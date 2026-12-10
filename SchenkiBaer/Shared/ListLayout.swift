import SwiftUI

/// How an overview shows its entries: as a list of wide cards, or as a grid of tiles. Kept per overview.
enum ListLayout: String {
    case list, grid

    /// `UserDefaults` keys for the gift and the people overview.
    static let giftsKey = "giftListLayout"
    static let peopleKey = "personListLayout"

    /// How many tiles sit side by side: two, or one at the largest text sizes, where two would squeeze the text.
    static func columns(for dynamicTypeSize: DynamicTypeSize) -> Int {
        dynamicTypeSize.isAccessibilitySize ? 1 : 2
    }
}

/// The toolbar button that switches between list and tiles. It shows what it switches to.
struct ListLayoutButton: View {
    @Binding var layout: ListLayout

    var body: some View {
        Button {
            withAnimation(.snappy) {
                layout = layout == .list ? .grid : .list
            }
        } label: {
            switch layout {
            case .list: Label("Als Kacheln anzeigen", systemImage: "square.grid.2x2")
            case .grid: Label("Als Liste anzeigen", systemImage: "list.bullet")
            }
        }
    }
}

extension Array {
    /// The elements in consecutive groups of `size`, the last one possibly shorter: the rows of a grid.
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) }
    }
}
