import SwiftData
import SwiftUI

/// Lets the user put the occasions in their own order, add custom occasions, and rename or delete them.
/// Opens ready for sorting, so the drag handles show right away.
struct OccasionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CustomOccasion.name) private var customOccasions: [CustomOccasion]
    @Query private var gifts: [Gift]
    @AppStorage(OccasionOrder.storageKey) private var builtInOrderText = ""
    @State private var renaming: CustomOccasion?
    @State private var isAdding = false
    @State private var newName = ""

    private var builtInOrder: [String] {
        OccasionOrder.decode(builtInOrderText)
    }

    private var sortedCustomOccasions: [CustomOccasion] {
        OccasionOrder.custom(customOccasions)
    }

    private var isSortedByUser: Bool {
        !builtInOrder.isEmpty || customOccasions.contains { $0.sortIndex != nil }
    }

    /// Number of gifts per built-in occasion.
    private var giftCounts: [Occasion: Int] {
        Dictionary(grouping: gifts.compactMap(\.occasion)) { $0 }.mapValues(\.count)
    }

    var body: some View {
        NavigationStack {
            List {
                builtInSection("Persönlich", category: .personal)
                builtInSection("Feiertage", category: .holiday)

                Section {
                    let occasions = sortedCustomOccasions
                    ForEach(Array(occasions.enumerated()), id: \.element.id) { index, occasion in
                        Button {
                            newName = occasion.name
                            renaming = occasion
                        } label: {
                            LabeledContent {
                                giftCount(occasion.gifts?.count ?? 0)
                            } label: {
                                Text(occasion.name)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityActions {
                            moveActions(at: index, count: occasions.count, move: moveCustomOccasions)
                        }
                    }
                    .onMove(perform: moveCustomOccasions)
                    .onDelete(perform: deleteCustomOccasions)
                } header: {
                    Text("Eigene")
                } footer: {
                    if customOccasions.isEmpty {
                        Text("Mit + fügst du eigene Anlässe hinzu.")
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
            // Always sortable, so the drag handles are visible without an extra tap.
            .environment(\.editMode, .constant(.active))
            .warmListBackground()
            .navigationTitle("Anlässe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen", systemImage: "xmark") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neuer Anlass", systemImage: "plus") {
                        newName = ""
                        isAdding = true
                    }
                }
            }
            .alert("Eigener Anlass", isPresented: $isAdding) {
                TextField("Name", text: $newName)
                    // Occasion names keep autocorrect, unlike the forms around them.
                    .autocorrectionDisabled(false)
                Button("Abbrechen", role: .cancel) {}
                Button("Hinzufügen") {
                    _ = OccasionChoice.findOrAdd(named: newName, among: customOccasions, in: modelContext)
                }
            } message: {
                Text("z. B. Diwali oder Ruhestand")
            }
            .alert("Anlass umbenennen", isPresented: isRenaming) {
                TextField("Name", text: $newName)
                    // Occasion names keep autocorrect, unlike the forms around them.
                    .autocorrectionDisabled(false)
                Button("Abbrechen", role: .cancel) {}
                Button("Sichern", action: rename)
            }
        }
    }

    private func builtInSection(_ title: LocalizedStringKey, category: Occasion.Category) -> some View {
        Section(title) {
            let occasions = OccasionOrder.builtIn(in: category, savedOrder: builtInOrder)
            ForEach(Array(occasions.enumerated()), id: \.element.id) { index, occasion in
                LabeledContent {
                    giftCount(giftCounts[occasion] ?? 0)
                } label: {
                    Text(occasion.title)
                }
                .accessibilityActions {
                    moveActions(at: index, count: occasions.count) { source, destination in
                        moveBuiltIn(in: category, from: source, to: destination)
                    }
                }
            }
            .onMove { source, destination in
                moveBuiltIn(in: category, from: source, to: destination)
            }
        }
    }

    /// Dragging is hard with VoiceOver, so each row also offers moving up or down by one.
    @ViewBuilder
    private func moveActions(at index: Int, count: Int, move: @escaping (IndexSet, Int) -> Void) -> some View {
        if index > 0 {
            Button("Nach oben verschieben") {
                move([index], index - 1)
            }
        }
        if index < count - 1 {
            Button("Nach unten verschieben") {
                // `move(fromOffsets:toOffset:)` counts the destination before removing the item.
                move([index], index + 2)
            }
        }
    }

    private func moveBuiltIn(in category: Occasion.Category, from source: IndexSet, to destination: Int) {
        var occasions = OccasionOrder.builtIn(in: category, savedOrder: builtInOrder)
        occasions.move(fromOffsets: source, toOffset: destination)
        builtInOrderText = OccasionOrder.encode(OccasionOrder.savedOrder(afterMoving: occasions, in: builtInOrder))
    }

    private func giftCount(_ count: Int) -> some View {
        Text("\(count) Geschenke")
            .monospacedDigit()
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
