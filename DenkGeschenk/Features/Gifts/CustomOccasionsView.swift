import SwiftData
import SwiftUI

/// Lists the user's own occasions to rename or delete them.
struct CustomOccasionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CustomOccasion.name) private var occasions: [CustomOccasion]
    @State private var renaming: CustomOccasion?
    @State private var newName = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(occasions) { occasion in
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
                    .onDelete(perform: deleteOccasions)
                } footer: {
                    if !occasions.isEmpty {
                        Text("Tippe auf einen Anlass, um ihn umzubenennen. Geschenke mit einem gelöschten Anlass haben danach keinen Anlass mehr.")
                    }
                }
            }
            .overlay {
                if occasions.isEmpty {
                    ContentUnavailableView("Noch keine eigenen Anlässe", systemImage: "calendar")
                }
            }
            .navigationTitle("Eigene Anlässe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        dismiss()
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

    private func deleteOccasions(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(occasions[index])
        }
    }
}

#Preview {
    CustomOccasionsView()
        .modelContainer(PreviewData.container)
}
