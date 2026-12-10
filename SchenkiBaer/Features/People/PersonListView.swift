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

    private var visiblePeople: [Person] {
        Person.sorted(people.filter { $0.matches(searchText: searchText) }, by: sortOrder)
    }

    var body: some View {
        NavigationStack(path: navigation.pathBinding) {
            List {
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
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Sortieren nach", selection: $sortOrder) {
                            ForEach(PersonSortOrder.allCases) { order in
                                Text(order.title).tag(order)
                            }
                        }
                    } label: {
                        Label("Sortieren", systemImage: "arrow.up.arrow.down")
                    }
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
