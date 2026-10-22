import SwiftData
import SwiftUI

struct PersonDetailView: View {
    let person: Person
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    var body: some View {
        // A deleted person can still be on screen while the view pops, so don't touch their data then.
        if person.isDeleted || person.modelContext == nil {
            Color.clear
        } else {
            content
        }
    }

    private var content: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    PersonAvatar(person: person, size: 96)
                    Text(person.name)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
            .listRowBackground(Color.clear)

            if let birthday = person.birthdayText {
                Section("Geburtstag") {
                    LabeledContent("Datum", value: birthday)
                    if let next = person.nextBirthdayText() {
                        LabeledContent("Nächster Geburtstag", value: next)
                    }
                    if let age = person.ageAtNextBirthday() {
                        LabeledContent("Wird", value: age.formatted())
                    }
                }
            }

            if !person.formattedAddress.isEmpty {
                Section("Adresse") {
                    Text(person.formattedAddress)
                        .textSelection(.enabled)
                    if let mapsURL {
                        Link(destination: mapsURL) {
                            Label("In Karten öffnen", systemImage: "map")
                        }
                    }
                }
            }

            if !person.notes.isEmpty {
                Section("Notizen") {
                    Text(person.notes)
                }
            }

            Section {
                Button("Person löschen", role: .destructive) {
                    isConfirmingDelete = true
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Bearbeiten") {
                isEditing = true
            }
        }
        .sheet(isPresented: $isEditing) {
            PersonEditView(person: person)
        }
        .confirmationDialog("„\(person.name)“ löschen?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                dismiss()
                modelContext.delete(person)
            }
        } message: {
            Text("Die Geschenke dieser Person bleiben erhalten.")
        }
    }

    private var mapsURL: URL? {
        let address = person.formattedAddress.replacingOccurrences(of: "\n", with: ", ")
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [URLQueryItem(name: "address", value: address)]
        return components?.url
    }
}

#Preview {
    NavigationStack {
        PersonDetailView(person: PreviewData.people[0])
    }
    .modelContainer(PreviewData.container)
}
