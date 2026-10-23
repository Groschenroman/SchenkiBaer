import SwiftData
import SwiftUI

/// A searchable list for choosing one or several people, with a button to add a new person.
/// Push it inside a `NavigationStack`. In single mode it goes back as soon as a person is chosen.
struct PersonPicker: View {
    let title: LocalizedStringKey
    @Binding var selection: Set<Person>
    var allowsMultiple = false
    /// Left out of the list, e.g. the recipients when choosing who gives the gift together.
    var excluded: Set<Person> = []

    @Query private var people: [Person]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var isAddingPerson = false

    private var visiblePeople: [Person] {
        Person.sorted(people.filter { !excluded.contains($0) && $0.matches(searchText: searchText) }, by: .name)
    }

    var body: some View {
        List {
            if !allowsMultiple, searchText.isEmpty {
                Button {
                    selection = []
                    dismiss()
                } label: {
                    row(checked: selection.isEmpty) {
                        Text("Niemand")
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection.isEmpty ? .isSelected : [])
            }
            ForEach(visiblePeople) { person in
                Button {
                    toggle(person)
                    if !allowsMultiple {
                        dismiss()
                    }
                } label: {
                    row(checked: selection.contains(person)) {
                        PersonAvatar(person: person, size: 32)
                        Text(person.name)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection.contains(person) ? .isSelected : [])
            }
        }
        .warmListBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .completingSearch(
            text: $searchText,
            prompt: "Personen durchsuchen",
            candidates: people.filter { !excluded.contains($0) }.map(\.name)
        )
        .overlay {
            if people.isEmpty {
                ContentUnavailableView("Noch keine Personen", systemImage: "person.2")
            } else if visiblePeople.isEmpty, !searchText.isEmpty {
                SearchWithoutResults(searchText: searchText)
            }
        }
        .toolbar {
            Button("Neue Person", systemImage: "plus") {
                isAddingPerson = true
            }
        }
        .sheet(isPresented: $isAddingPerson) {
            // Select the new person, but stay here: going back while the sheet closes can get lost.
            PersonEditView { person in
                toggle(person)
            }
        }
    }

    private func row(checked: Bool, @ViewBuilder content: () -> some View) -> some View {
        HStack(spacing: 12) {
            content()
            Spacer()
            if checked {
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
                    .fontWeight(.semibold)
                    // VoiceOver hears "selected" from the button's trait instead.
                    .accessibilityHidden(true)
            }
        }
        // The plain button style only reacts to taps on content, so make the whole row tappable.
        .contentShape(Rectangle())
    }

    private func toggle(_ person: Person) {
        if !allowsMultiple {
            selection = [person]
        } else if selection.contains(person) {
            selection.remove(person)
        } else {
            selection.insert(person)
        }
    }
}

#Preview {
    @Previewable @State var selection: Set<Person> = []
    NavigationStack {
        PersonPicker(title: "Gemeinsam mit", selection: $selection, allowsMultiple: true)
    }
    .modelContainer(PreviewData.container)
}
