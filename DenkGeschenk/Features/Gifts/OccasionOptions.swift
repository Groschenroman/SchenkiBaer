import SwiftUI

/// The choices for an occasion `Picker` with an `Occasion?` selection: "Kein Anlass",
/// then personal occasions and holidays in their own groups, then "Sonstiges".
struct OccasionOptions: View {
    var body: some View {
        Text("Kein Anlass").tag(Occasion?.none)
        Section("Persönlich") {
            options(in: .personal)
        }
        Section("Feiertage") {
            options(in: .holiday)
        }
        options(in: .other)
    }

    private func options(in category: Occasion.Category) -> some View {
        ForEach(Occasion.allCases.filter { $0.category == category }) { occasion in
            Text(occasion.title).tag(Optional(occasion))
        }
    }
}
