import SwiftData
import SwiftUI

/// The form for a new gift, or for editing `gift` when one is passed in.
struct GiftEditView: View {
    let gift: Gift?
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(BearStage.self) private var bearStage: BearStage?
    @State private var draft: GiftDraft
    @FocusState private var isTitleFocused: Bool
    private let originalDraft: GiftDraft

    /// Pass `recipient` to pre-fill it for a new gift.
    init(gift: Gift? = nil, recipient: Person? = nil) {
        self.gift = gift
        let draft = gift.map { GiftDraft(gift: $0) } ?? GiftDraft(recipient: recipient)
        _draft = State(initialValue: draft)
        originalDraft = draft
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Titel", text: $draft.title)
                        .focused($isTitleFocused)
                    PhotoField(photoData: $draft.photoData)
                }

                Section {
                    StatusPicker(selection: $draft.status)
                    OccasionPicker(selection: $draft.occasion.animation())
                    if draft.occasion == .builtIn(.other) {
                        TextField("Anlass", text: $draft.occasionNote, prompt: Text("z. B. Abschied"))
                    } else if draft.occasion != nil {
                        TextField("Details zum Anlass", text: $draft.occasionNote, prompt: Text("Details (optional)"))
                            // Details are written like notes, unlike the names and titles around them.
                            .autocorrectionDisabled(false)
                    }
                    Toggle("Datum festlegen", isOn: $draft.hasGiftDate.animation())
                    if draft.hasGiftDate {
                        DatePicker("Datum", selection: $draft.giftDate, displayedComponents: .date)
                    }
                } footer: {
                    if !draft.hasGiftDate, draft.status != .given, let due = automaticDue {
                        Text("Ohne eigenes Datum gilt automatisch der \(due.longText).")
                    }
                }

                Section("Personen") {
                    NavigationLink {
                        PersonPicker(title: "Für", selection: $draft.recipients, allowsMultiple: true)
                    } label: {
                        LabeledContent("Für") {
                            Text(names(of: draft.recipients) ?? String(localized: "Niemand"))
                        }
                    }
                    NavigationLink {
                        PersonPicker(
                            title: "Gemeinsam mit",
                            selection: $draft.contributors,
                            allowsMultiple: true,
                            excluded: draft.recipients
                        )
                    } label: {
                        LabeledContent("Gemeinsam mit") {
                            Text(names(of: draft.contributors.subtracting(draft.recipients)) ?? String(localized: "Niemand"))
                        }
                    }
                }

                Section {
                    Picker("Menge", selection: $draft.quantity.animation()) {
                        ForEach(GiftDraft.quantities, id: \.self) { quantity in
                            Text(quantity, format: .number).tag(quantity)
                        }
                    }
                    LabeledContent(draft.quantity > 1 ? "Preis pro Stück" : "Preis") {
                        HStack {
                            TextField("Preis", text: $draft.priceText, prompt: Text("0,00"))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .accessibilityLabel(Text("Preis in Euro"))
                            Text("€")
                                .foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                    }
                    TextField("Website", text: $draft.urlString, prompt: Text("z. B. www.shop.de/produkt"))
                        .keyboardType(.URL)
                        .textContentType(.URL)
                        .textInputAutocapitalization(.never)
                } footer: {
                    if !draft.isPriceValid {
                        Text("Bitte gib einen gültigen Preis ein, z. B. 24,90.")
                            .foregroundStyle(.red)
                    }
                }

                Section("Notizen") {
                    TextField("Notizen", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...)
                        // Notes are ordinary sentences, unlike the names and titles around them.
                        .autocorrectionDisabled(false)
                }
            }
            // Names, titles and notes are often brand names or personal words autocorrect would mangle.
            .autocorrectionDisabled()
            .warmListBackground()
            .navigationTitle(gift == nil ? "Neues Geschenk" : "Bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(draft != originalDraft)
            .onChange(of: draft.hasGiftDate) { _, hasDate in
                // Setting a date of one's own starts from the automatic one, which is usually close.
                if hasDate, gift?.giftDate == nil, let due = automaticDue {
                    draft.giftDate = due.date
                }
            }
            .onAppear {
                // A new gift starts with typing its title.
                if gift == nil {
                    isTitleFocused = true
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

    /// The date the gift gets without one of its own: its recipients' next birthday or its holiday's next day.
    private var automaticDue: GiftDue? {
        Gift.automaticDue(occasion: draft.occasion?.builtIn, recipients: Array(draft.recipients))
    }

    private func names(of people: Set<Person>) -> String? {
        let names = Person.sorted(Array(people), by: .name).map(\.name)
        return names.isEmpty ? nil : names.formatted(.list(type: .and))
    }

    private func save() {
        let target = gift ?? Gift(title: draft.trimmedTitle)
        if gift == nil {
            modelContext.insert(target)
            // The bear cheers once this sheet has closed.
            bearStage?.play(.cheer, after: 0.45)
        }
        draft.apply(to: target)
        dismiss()
    }
}

#Preview("Neu") {
    GiftEditView()
        .modelContainer(PreviewData.container)
}

#Preview("Bearbeiten") {
    GiftEditView(gift: PreviewData.gifts[0])
        .modelContainer(PreviewData.container)
}
