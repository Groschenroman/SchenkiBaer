import SwiftData
import SwiftUI

/// Lets the user pick an existing gift and add `person` to its recipients.
struct AssignGiftView: View {
    let person: Person
    @Query(sort: \Gift.createdAt, order: .reverse) private var gifts: [Gift]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var candidates: [Gift] {
        Gift.assignable(to: person, from: gifts).filter { $0.matches(status: nil, searchText: searchText) }
    }

    var body: some View {
        NavigationStack {
            List(candidates) { gift in
                Button {
                    gift.recipients = (gift.recipients ?? []) + [person]
                    // Someone a gift is for doesn't also chip in for it.
                    gift.contributors = (gift.contributors ?? []).filter { $0 != person }
                    dismiss()
                } label: {
                    GiftRow(gift: gift)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .warmListBackground()
            .navigationTitle("Geschenk zuordnen")
            .navigationBarTitleDisplayMode(.inline)
            .completingSearch(
                text: $searchText,
                prompt: "Geschenke durchsuchen",
                candidates: Gift.assignable(to: person, from: gifts).map(\.title)
            )
            .overlay {
                if candidates.isEmpty, !searchText.isEmpty {
                    SearchWithoutResults(searchText: searchText)
                } else if candidates.isEmpty {
                    ContentUnavailableView(
                        "Keine Geschenke zum Zuordnen",
                        systemImage: "gift",
                        description: Text("Lege zuerst Geschenke an, die noch niemandem gehören.")
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AssignGiftView(person: PreviewData.people[2])
        .modelContainer(PreviewData.container)
}
