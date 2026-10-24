import Contacts
import SwiftData
import SwiftUI

/// The form for a new person, or for editing `person` when one is passed in.
struct PersonEditView: View {
    let person: Person?
    var onSave: ((Person) -> Void)?
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var draft: PersonDraft
    @State private var isPickingContact = false
    @FocusState private var isNameFocused: Bool
    @ScaledMetric private var postalCodeWidth: CGFloat = 80
    private let originalDraft: PersonDraft

    /// `onSave` receives the saved person, e.g. to select a newly added person in a picker.
    init(person: Person? = nil, onSave: ((Person) -> Void)? = nil) {
        self.person = person
        self.onSave = onSave
        let draft = person.map { PersonDraft(person: $0) } ?? PersonDraft()
        _draft = State(initialValue: draft)
        originalDraft = draft
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button("Aus Kontakten übernehmen", systemImage: "person.crop.circle.badge.plus") {
                        isPickingContact = true
                    }
                    .background(ContactPicker(isPresented: $isPickingContact, onSelect: importContact))
                } footer: {
                    if person != nil {
                        Text("Felder, die im Kontakt ausgefüllt sind, werden überschrieben.")
                    }
                }

                Section {
                    TextField("Name", text: $draft.name)
                        .textContentType(.name)
                        .focused($isNameFocused)
                    PhotoField(photoData: $draft.photoData)
                }

                Section {
                    Toggle("Geburtstag", isOn: $draft.hasBirthday.animation())
                    if draft.hasBirthday {
                        DatePicker("Datum", selection: $draft.birthday, in: ...Date.now, displayedComponents: .date)
                    }
                } footer: {
                    if draft.hasBirthday, Calendar.current.component(.year, from: draft.birthday) == Person.unknownBirthYear {
                        Text("Das Geburtsjahr ist unbekannt. Du kannst es oben eintragen.")
                    }
                }

                Section("Adresse") {
                    TextField("Straße und Hausnummer", text: $draft.street)
                        .textContentType(.fullStreetAddress)
                    HStack {
                        TextField("PLZ", text: $draft.postalCode)
                            .textContentType(.postalCode)
                            .keyboardType(.numbersAndPunctuation)
                            .frame(maxWidth: postalCodeWidth)
                        TextField("Ort", text: $draft.city)
                            .textContentType(.addressCity)
                    }
                    TextField("Land", text: $draft.country)
                        .textContentType(.countryName)
                }

                Section("Notizen") {
                    TextField("z. B. Lieblingsfarbe, Hobbys, Größen", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...)
                }
            }
            // Names, titles and notes are often brand names or personal words autocorrect would mangle.
            .autocorrectionDisabled()
            .warmListBackground()
            .navigationTitle(person == nil ? "Neue Person" : "Bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(draft != originalDraft)
            .onAppear {
                // A new person starts with typing their name.
                if person == nil {
                    isNameFocused = true
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern", action: save)
                        .disabled(!draft.canSave)
                }
            }
        }
    }

    private func importContact(_ contact: CNContact) {
        draft.importContact(contact)
        // Contact photos can be large, so shrink them like any other photo.
        guard let photo = draft.photoData, photo != originalDraft.photoData else { return }
        Task {
            draft.photoData = await ImageDownscaler.downscaled(photo)
        }
    }

    private func save() {
        let target = person ?? Person(name: draft.trimmedName)
        if person == nil {
            // A color of its own, apart from everyone else's.
            target.avatarHue = AvatarHues.fresh(in: modelContext)
            modelContext.insert(target)
        }
        draft.apply(to: target)
        onSave?(target)
        dismiss()
    }
}

#Preview("Neu") {
    PersonEditView()
        .modelContainer(PreviewData.container)
}

#Preview("Bearbeiten") {
    PersonEditView(person: PreviewData.people[0])
        .modelContainer(PreviewData.container)
}
