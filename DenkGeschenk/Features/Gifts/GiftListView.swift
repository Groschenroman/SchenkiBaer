import SwiftData
import SwiftUI

struct GiftListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Gift.createdAt, order: .reverse) private var gifts: [Gift]
    @State private var statusFilter: GiftStatus?
    @State private var searchText = ""
    @State private var isAddingGift = false

    private var filteredGifts: [Gift] {
        gifts.filter { $0.matches(status: statusFilter, searchText: searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredGifts) { gift in
                    NavigationLink(value: gift) {
                        GiftRow(gift: gift)
                    }
                }
                .onDelete(perform: deleteGifts)
            }
            .navigationTitle("Geschenke")
            .navigationDestination(for: Gift.self) { gift in
                GiftDetailView(gift: gift)
            }
            .navigationDestination(for: Person.self) { person in
                PersonDetailView(person: person)
            }
            .searchable(text: $searchText, prompt: "Geschenke durchsuchen")
            .overlay { emptyState }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    filterMenu
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neues Geschenk", systemImage: "plus") {
                        isAddingGift = true
                    }
                }
            }
            .sheet(isPresented: $isAddingGift) {
                GiftEditView()
            }
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Status", selection: $statusFilter) {
                Text("Alle").tag(GiftStatus?.none)
                ForEach(GiftStatus.allCases) { status in
                    status.label.tag(Optional(status))
                }
            }
        } label: {
            Label(
                "Filter",
                systemImage: statusFilter == nil
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if gifts.isEmpty {
            ContentUnavailableView {
                Label("Noch keine Geschenkideen", systemImage: "gift")
            } description: {
                Text("Halte Ideen fest, sobald sie dir einfallen.")
            } actions: {
                Button("Geschenk hinzufügen") {
                    isAddingGift = true
                }
                .buttonStyle(.borderedProminent)
            }
        } else if filteredGifts.isEmpty, !searchText.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else if filteredGifts.isEmpty {
            ContentUnavailableView {
                Label("Keine Geschenke mit diesem Status", systemImage: "line.3.horizontal.decrease.circle")
            } actions: {
                Button("Alle anzeigen") {
                    statusFilter = nil
                }
            }
        }
    }

    private func deleteGifts(at offsets: IndexSet) {
        let gifts = filteredGifts
        for index in offsets {
            modelContext.delete(gifts[index])
        }
    }
}

#Preview {
    GiftListView()
        .modelContainer(PreviewData.container)
}

#Preview("Leer") {
    GiftListView()
        .modelContainer(for: [Gift.self, Person.self], inMemory: true)
}
