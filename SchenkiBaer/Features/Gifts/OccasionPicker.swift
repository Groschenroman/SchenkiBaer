import SwiftData
import SwiftUI

/// A form row for choosing a gift's occasion. Its menu also lets the user add and manage their own occasions.
struct OccasionPicker: View {
    @Binding var selection: OccasionChoice?
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CustomOccasion.name) private var customOccasions: [CustomOccasion]
    @State private var isAdding = false
    @State private var newName = ""
    @State private var isManaging = false
    @AppStorage(OccasionOrder.storageKey) private var builtInOrderText = ""

    var body: some View {
        LabeledContent {
            menu
        } label: {
            Text("Anlass")
        }
        .alert("Eigener Anlass", isPresented: $isAdding) {
            TextField("Name", text: $newName)
                // Occasion names keep autocorrect, unlike the forms around them.
                .autocorrectionDisabled(false)
            Button("Abbrechen", role: .cancel) {}
            Button("Hinzufügen", action: addOccasion)
        } message: {
            Text("z. B. Diwali oder Ruhestand")
        }
        .sheet(isPresented: $isManaging) {
            OccasionsView()
        }
        .onChange(of: customOccasions) {
            // The selected custom occasion was deleted in the manager.
            if case .custom(let occasion) = selection, !customOccasions.contains(occasion) {
                selection = nil
            }
        }
    }

    /// Only the value opens the menu, as with a system picker: with the whole row as its label, the menu would
    /// morph back into the row when closing, wobbling if the list scrolls meanwhile.
    private var menu: some View {
        Menu {
            option(nil, title: String(localized: "Kein Anlass"))
            Section("Persönlich") {
                builtInOptions(in: .personal)
            }
            Section("Feiertage") {
                builtInOptions(in: .holiday)
            }
            if !customOccasions.isEmpty {
                Section("Eigene") {
                    ForEach(OccasionOrder.custom(customOccasions)) { occasion in
                        option(.custom(occasion), title: occasion.name)
                    }
                }
            }
            Section {
                builtInOptions(in: .other)
            }
            Section {
                Button("Eigener Anlass …", systemImage: "plus") {
                    newName = ""
                    isAdding = true
                }
                Button("Anlässe verwalten", systemImage: "arrow.up.arrow.down") {
                    isManaging = true
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(selection?.title ?? String(localized: "Kein Anlass"))
                Image(systemName: "chevron.up.chevron.down")
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.secondary)
        }
        .tint(.primary)
        .accessibilityLabel(Text("Anlass"))
        .accessibilityValue(Text(selection?.title ?? String(localized: "Kein Anlass")))
    }

    private func builtInOptions(in category: Occasion.Category) -> some View {
        ForEach(OccasionOrder.builtIn(in: category, savedOrder: OccasionOrder.decode(builtInOrderText))) { occasion in
            option(.builtIn(occasion), title: String(localized: occasion.title))
        }
    }

    private func option(_ choice: OccasionChoice?, title: String) -> some View {
        Button {
            selection = choice
        } label: {
            if selection == choice {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
        .accessibilityAddTraits(selection == choice ? .isSelected : [])
    }

    private func addOccasion() {
        if let occasion = OccasionChoice.findOrAdd(named: newName, among: customOccasions, in: modelContext) {
            selection = occasion
        }
    }
}

#Preview {
    @Previewable @State var selection: OccasionChoice? = .builtIn(.birthday)
    Form {
        OccasionPicker(selection: $selection)
    }
    .modelContainer(PreviewData.container)
}
