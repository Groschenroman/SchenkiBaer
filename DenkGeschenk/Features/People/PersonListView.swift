import SwiftData
import SwiftUI

struct PersonListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var people: [Person]
    @State private var sortOrder = PersonSortOrder.name
    @State private var searchText = ""
    @State private var isAddingPerson = false

    private var visiblePeople: [Person] {
        Person.sorted(people.filter { $0.matches(searchText: searchText) }, by: sortOrder)
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(visiblePeople) { person in
                    NavigationLink(value: person) {
                        PersonRow(person: person)
                    }
                }
                .onDelete(perform: deletePeople)
            }
            .navigationTitle("Personen")
            .navigationDestination(for: Person.self) { person in
                PersonDetailView(person: person)
            }
            .navigationDestination(for: Gift.self) { gift in
                GiftDetailView(gift: gift)
            }
            .searchable(text: $searchText, prompt: "Personen durchsuchen")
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
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if people.isEmpty {
            ContentUnavailableView {
                Label("Noch keine Personen", systemImage: "person.2")
            } description: {
                Text("Lege Personen an oder übernimm sie aus deinen Kontakten.")
            } actions: {
                Button("Person hinzufügen") {
                    isAddingPerson = true
                }
                .buttonStyle(.borderedProminent)
            }
        } else if visiblePeople.isEmpty {
            ContentUnavailableView.search(text: searchText)
        }
    }

    private func deletePeople(at offsets: IndexSet) {
        let people = visiblePeople
        for index in offsets {
            modelContext.delete(people[index])
        }
    }
}

#Preview {
    PersonListView()
        .modelContainer(PreviewData.container)
}

#Preview("Leer") {
    PersonListView()
        .modelContainer(for: [Gift.self, Person.self], inMemory: true)
}
