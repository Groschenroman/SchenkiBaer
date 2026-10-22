import SwiftData
import SwiftUI

struct GiftListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Gift.createdAt, order: .reverse) private var gifts: [Gift]
    @State private var statusFilter: GiftStatus?
    @State private var searchText = ""
    @State private var isAddingGift = false
    @State private var giftToDelete: Gift?
    @State private var giftToChangeStatus: Gift?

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
                    .swipeActions {
                        // No destructive role: that would remove the row before the user confirms.
                        Button("Löschen", systemImage: "trash") {
                            giftToDelete = gift
                        }
                        .tint(.red)
                    }
                    .swipeActions(edge: .leading) {
                        Button("Status ändern", systemImage: "arrow.triangle.2.circlepath") {
                            giftToChangeStatus = gift
                        }
                        .tint(.indigo)
                    }
                }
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
            .confirmationDialog(
                "„\(giftToDelete?.title ?? "")“ löschen?",
                isPresented: isConfirmingDelete,
                titleVisibility: .visible,
                presenting: giftToDelete
            ) { gift in
                Button("Löschen", role: .destructive) {
                    modelContext.delete(gift)
                }
            }
            .confirmationDialog(
                "Status von „\(giftToChangeStatus?.title ?? "")“",
                isPresented: isChangingStatus,
                titleVisibility: .visible,
                presenting: giftToChangeStatus
            ) { gift in
                ForEach(GiftStatus.allCases.filter { $0 != gift.status }) { status in
                    Button {
                        withAnimation {
                            gift.status = status
                        }
                    } label: {
                        Text(status.title)
                    }
                }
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

    private var isChangingStatus: Binding<Bool> {
        Binding {
            giftToChangeStatus != nil
        } set: {
            if !$0 { giftToChangeStatus = nil }
        }
    }

    private var isConfirmingDelete: Binding<Bool> {
        Binding {
            giftToDelete != nil
        } set: {
            if !$0 { giftToDelete = nil }
        }
    }
}

#Preview {
    GiftListView()
        .modelContainer(PreviewData.container)
}

#Preview("Leer") {
    GiftListView()
        .modelContainer(for: AppSchema.models, inMemory: true)
}
