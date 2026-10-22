import SwiftData
import SwiftUI

/// The form for a new gift, or for editing `gift` when one is passed in.
struct GiftEditView: View {
    let gift: Gift?
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var draft: GiftDraft
    private let originalDraft: GiftDraft

    init(gift: Gift? = nil) {
        self.gift = gift
        let draft = gift.map { GiftDraft(gift: $0) } ?? GiftDraft()
        _draft = State(initialValue: draft)
        originalDraft = draft
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Titel", text: $draft.title)
                    PhotoField(photoData: $draft.photoData)
                }

                Section {
                    Picker("Status", selection: $draft.status) {
                        ForEach(GiftStatus.allCases) { status in
                            status.label.tag(status)
                        }
                    }
                    Picker("Anlass", selection: $draft.occasion.animation()) {
                        Text("Kein Anlass").tag(Occasion?.none)
                        ForEach(Occasion.allCases) { occasion in
                            Text(occasion.title).tag(Optional(occasion))
                        }
                    }
                    if draft.occasion == .other {
                        TextField("Anlass", text: $draft.occasionNote, prompt: Text("z. B. Einweihungsfeier"))
                    } else if draft.occasion != nil {
                        TextField("Details zum Anlass", text: $draft.occasionNote, prompt: Text("Details (optional)"))
                    }
                    Toggle("Datum festlegen", isOn: $draft.hasGiftDate.animation())
                    if draft.hasGiftDate {
                        DatePicker("Datum", selection: $draft.giftDate, displayedComponents: .date)
                    }
                }

                Section {
                    LabeledContent("Preis") {
                        HStack {
                            TextField("Preis", text: $draft.priceText, prompt: Text("0,00"))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                            Text("€")
                                .foregroundStyle(.secondary)
                        }
                    }
                    TextField("Website", text: $draft.urlString, prompt: Text("z. B. www.shop.de/produkt"))
                        .keyboardType(.URL)
                        .textContentType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } footer: {
                    if !draft.isPriceValid {
                        Text("Bitte gib einen gültigen Preis ein, z. B. 24,90.")
                            .foregroundStyle(.red)
                    }
                }

                Section("Notizen") {
                    TextField("Notizen", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...)
                }
            }
            .navigationTitle(gift == nil ? "Neues Geschenk" : "Bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(draft != originalDraft)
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

    private func save() {
        let target = gift ?? Gift(title: draft.trimmedTitle)
        if gift == nil {
            modelContext.insert(target)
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
