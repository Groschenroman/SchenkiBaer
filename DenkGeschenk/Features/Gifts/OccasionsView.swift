import SwiftData
import SwiftUI

/// Lets the user put the occasions in their own order, and rename or delete their custom occasions.
struct OccasionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CustomOccasion.name) private var customOccasions: [CustomOccasion]
    @AppStorage(OccasionOrder.storageKey) private var builtInOrderText = ""
    @State private var renaming: CustomOccasion?
    @State private var newName = ""
    @State private var editMode = EditMode.inactive

    private var builtInOrder: [String] {
        OccasionOrder.decode(builtInOrderText)
    }

    private var sortedCustomOccasions: [CustomOccasion] {
        OccasionOrder.custom(customOccasions)
    }

    private var isSortedByUser: Bool {
        !builtInOrder.isEmpty || customOccasions.contains { $0.sortIndex != nil }
    }

    var body: some View {
        NavigationStack {
            List {
                builtInSection("Persönlich", category: .personal)
                builtInSection("Feiertage", category: .holiday)

                Section {
                    ForEach(sortedCustomOccasions) { occasion in
                        Button {
                            newName = occasion.name
                            renaming = occasion
                        } label: {
                            LabeledContent(occasion.name) {
                                Text("\(occasion.gifts?.count ?? 0) Geschenke")
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .onMove(perform: moveCustomOccasions)
                    .onDelete(perform: deleteCustomOccasions)
                } header: {
                    Text("Eigene")
                } footer: {
                    if customOccasions.isEmpty {
                        Text("Eigene Anlässe fügst du im Anlass-Menü eines Geschenks hinzu.")
                    } else {
                        Text("Tippe auf einen eigenen Anlass, um ihn umzubenennen. Geschenke mit einem gelöschten Anlass haben danach keinen Anlass mehr.")
                    }
                }

                if isSortedByUser {
                    Section {
                        Button("Alphabetisch sortieren", systemImage: "textformat.abc", action: sortAlphabetically)
                    }
                }
            }
            .environment(\.editMode, $editMode)
            .navigationTitle("Anlässe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen", systemImage: "xmark") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(editMode.isEditing ? "Fertig" : "Sortieren") {
                        withAnimation {
                            editMode = editMode.isEditing ? .inactive : .active
                        }
                    }
                }
            }
            .alert("Anlass umbenennen", isPresented: isRenaming) {
                TextField("Name", text: $newName)
                Button("Abbrechen", role: .cancel) {}
                Button("Sichern", action: rename)
            }
        }
    }

    private func builtInSection(_ title: LocalizedStringKey, category: Occasion.Category) -> some View {
        Section(title) {
            ForEach(OccasionOrder.builtIn(in: category, savedOrder: builtInOrder)) { occasion in
                Text(occasion.title)
            }
            .onMove { source, destination in
                var occasions = OccasionOrder.builtIn(in: category, savedOrder: builtInOrder)
                occasions.move(fromOffsets: source, toOffset: destination)
                builtInOrderText = OccasionOrder.encode(OccasionOrder.savedOrder(afterMoving: occasions, in: builtInOrder))
            }
        }
    }

    private var isRenaming: Binding<Bool> {
        Binding {
            renaming != nil
        } set: {
            if !$0 { renaming = nil }
        }
    }

    private func rename() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        renaming?.name = name
    }

    private func moveCustomOccasions(from source: IndexSet, to destination: Int) {
        var occasions = sortedCustomOccasions
        occasions.move(fromOffsets: source, toOffset: destination)
        for (index, occasion) in occasions.enumerated() {
            occasion.sortIndex = index
        }
    }

    private func deleteCustomOccasions(at offsets: IndexSet) {
        let occasions = sortedCustomOccasions
        for index in offsets {
            modelContext.delete(occasions[index])
        }
    }

    private func sortAlphabetically() {
        builtInOrderText = ""
        for occasion in customOccasions {
            occasion.sortIndex = nil
        }
    }
}

#Preview {
    OccasionsView()
        .modelContainer(PreviewData.container)
}
