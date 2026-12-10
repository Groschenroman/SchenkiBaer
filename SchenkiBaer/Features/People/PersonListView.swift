import SwiftData
import SwiftUI

struct PersonListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var people: [Person]
    @State private var sortOrder = PersonSortOrder.name
    @State private var searchText = ""
    /// The gift and people pages open in this tab.
    @State private var navigation = RouteNavigation()
    @State private var isAddingPerson = false
    @State private var personToDelete: Person?
    @AppStorage(ListLayout.peopleKey) private var layout = ListLayout.list
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var visiblePeople: [Person] {
        Person.sorted(people.filter { $0.matches(searchText: searchText) }, by: sortOrder)
    }

    var body: some View {
        NavigationStack(path: navigation.pathBinding) {
            List {
                switch layout {
                case .list: rows
                case .grid: tileRows
                }
                if !visiblePeople.isEmpty {
                    CafeScene()
                        .listEndScene()
                }
            }
            .listStyle(.plain)
            // The empty list and the search without results have their own bear.
            .bearPeeksWhenPulledDown(isEnabled: !visiblePeople.isEmpty)
            .warmListBackground()
            .navigationTitle("Personen")
            .routeDestinations()
            .completingSearch(
                text: $searchText,
                prompt: "Personen durchsuchen",
                candidates: people.flatMap { [$0.name, $0.city] }.filter { !$0.isEmpty }
            )
            .overlay { emptyState }
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Menu {
                        Picker("Sortieren nach", selection: $sortOrder) {
                            ForEach(PersonSortOrder.allCases) { order in
                                Text(order.title).tag(order)
                            }
                        }
                    } label: {
                        Label("Sortieren", systemImage: "arrow.up.arrow.down")
                    }
                    ListLayoutButton(layout: $layout)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neue Person", systemImage: "plus") {
                        isAddingPerson = true
                    }
                }
            }
            .sheet(isPresented: $isAddingPerson) {
                PersonEditView()
            }
            .confirmationDialog(
                "„\(personToDelete?.name ?? "")“ löschen?",
                isPresented: isConfirmingDelete,
                titleVisibility: .visible,
                presenting: personToDelete
            ) { person in
                Button("Löschen", role: .destructive) {
                    modelContext.delete(person)
                }
            } message: { _ in
                Text("Die Geschenke dieser Person bleiben erhalten.")
            }
        }
        // Only on the list itself; on a person's or gift's page, swiping right goes back.
        .swipesBetweenTabs(isEnabled: navigation.path.isEmpty)
        .environment(navigation)
    }

    private var rows: some View {
        ForEach(visiblePeople) { person in
            NavigationLink(value: Route.person(person)) {
                PersonRow(person: person)
                    // Stretched, so every card is as wide as the list.
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .card()
            }
            .navigationLinkIndicatorVisibility(.hidden)
            .cardRow()
            .swipeActions {
                // No destructive role: that would remove the row before the user confirms.
                Button("Löschen", systemImage: "trash") {
                    personToDelete = person
                }
                .tint(.red)
            }
        }
    }

    private var columns: Int { ListLayout.columns(for: dynamicTypeSize) }

    /// The people as tiles, as many side by side as fit; holding one offers deleting it.
    private var tileRows: some View {
        ForEach(visiblePeople.chunked(into: columns), id: \.first?.id) { row in
            HStack(alignment: .top, spacing: 10) {
                ForEach(row) { person in
                    Button {
                        navigation.pathBinding.wrappedValue = navigation.path + [.person(person)]
                    } label: {
                        PersonTile(person: person)
                            .frame(maxHeight: .infinity, alignment: .top)
                    }
                    // A button of its own in the list's row, which holds two.
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                    .contextMenu {
                        Button("Löschen", systemImage: "trash", role: .destructive) {
                            personToDelete = person
                        }
                    }
                    .accessibilityActions {
                        Button("Löschen") {
                            personToDelete = person
                        }
                    }
                }
                // The last row keeps the tiles' width when it isn't full.
                ForEach(row.count..<columns, id: \.self) { _ in
                    Color.clear
                        .frame(maxWidth: .infinity)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .cardRow()
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if people.isEmpty {
            ContentUnavailableView {
                BearLabel(title: Text("Noch keine Personen"), scene: .people)
            } description: {
                Text("Lege Personen an oder übernimm sie aus deinen Kontakten.")
            } actions: {
                Button("Person hinzufügen") {
                    isAddingPerson = true
                }
                .buttonStyle(.borderedProminent)
                // White text would be too faint on the light dark-mode accent color.
                .foregroundStyle(Color(.systemBackground))
            }
        } else if visiblePeople.isEmpty {
            SearchWithoutResults(searchText: searchText)
        }
    }

    private var isConfirmingDelete: Binding<Bool> {
        Binding {
            personToDelete != nil
        } set: {
            if !$0 { personToDelete = nil }
        }
    }
}

#Preview {
    PersonListView()
        .modelContainer(PreviewData.container)
}

#Preview("Leer") {
    PersonListView()
        .modelContainer(for: AppSchema.models, inMemory: true)
}
