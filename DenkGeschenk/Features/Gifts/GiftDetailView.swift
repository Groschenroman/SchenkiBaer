import SwiftData
import SwiftUI

struct GiftDetailView: View {
    @Bindable var gift: Gift
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    var body: some View {
        // A deleted gift can still be on screen while the view pops, so don't touch its data then.
        if gift.isDeleted || gift.modelContext == nil {
            Color.clear
        } else {
            content
        }
    }

    private var content: some View {
        List {
            if let image = gift.photoData.flatMap(UIImage.init(data:)) {
                Section {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                Picker("Status", selection: $gift.status) {
                    ForEach(GiftStatus.allCases) { status in
                        status.label.tag(status)
                    }
                }
                Picker("Anlass", selection: $gift.occasion) {
                    Text("Kein Anlass").tag(Occasion?.none)
                    ForEach(Occasion.allCases) { occasion in
                        Text(occasion.title).tag(Optional(occasion))
                    }
                }
                // The note is kept when the occasion changes, so show it on its own.
                if gift.occasion != nil, let note = gift.occasionNote, !note.isEmpty {
                    LabeledContent(gift.occasion == .other ? "Was" : "Details", value: note)
                }
                if let price = gift.price {
                    LabeledContent("Preis") {
                        Text(price, format: .currency(code: "EUR"))
                    }
                }
                if let giftDate = gift.giftDate {
                    LabeledContent(gift.status == .given ? "Verschenkt am" : "Datum") {
                        Text(giftDate, format: .dateTime.day().month(.wide).year())
                    }
                }
                if let recipient = gift.recipient {
                    NavigationLink(value: recipient) {
                        LabeledContent("Für", value: recipient.name)
                    }
                }
                if let contributors = gift.contributorNames {
                    LabeledContent("Gemeinsam mit", value: contributors)
                }
            }

            if let url = gift.url {
                Section("Website") {
                    Link(destination: url) {
                        Label(url.host() ?? url.absoluteString, systemImage: "safari")
                    }
                }
            }

            if !gift.notes.isEmpty {
                Section("Notizen") {
                    Text(gift.notes)
                }
            }

            Section {
                Button("Geschenk löschen", role: .destructive) {
                    isConfirmingDelete = true
                }
            }
        }
        .navigationTitle(gift.title)
        .toolbar {
            Button("Bearbeiten") {
                isEditing = true
            }
        }
        .sheet(isPresented: $isEditing) {
            GiftEditView(gift: gift)
        }
        .confirmationDialog("„\(gift.title)“ löschen?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                dismiss()
                modelContext.delete(gift)
            }
        }
    }
}

#Preview {
    NavigationStack {
        GiftDetailView(gift: PreviewData.gifts[0])
    }
    .modelContainer(PreviewData.container)
}
