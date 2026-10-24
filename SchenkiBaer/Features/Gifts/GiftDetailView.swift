import SwiftData
import SwiftUI

struct GiftDetailView: View {
    @Bindable var gift: Gift
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(BearStage.self) private var bearStage: BearStage?
    @Environment(RouteNavigation.self) private var navigation: RouteNavigation?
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
            Section {
                if let image = gift.photoData.flatMap(UIImage.init(data:)) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(.rect(cornerRadius: 22, style: .continuous))
                        .accessibilityLabel(Text("Foto"))
                } else {
                    GiftHeader(gift: gift)
                        .frame(height: 160)
                }
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)

            Section {
                // A menu with its own label rather than a plain picker: the picker's value puts the status icon
                // right against its name.
                Menu {
                    Picker("Status", selection: $gift.status) {
                        ForEach(GiftStatus.allCases) { status in
                            status.label.tag(status)
                        }
                    }
                    .pickerStyle(.inline)
                } label: {
                    LabeledContent {
                        HStack(spacing: 4) {
                            // Icon and name side by side rather than as a `Label`: a menu lays out its label's
                            // labels itself, ignoring their style, and puts the icon right against the name.
                            HStack(spacing: 10) {
                                Image(systemName: gift.status.systemImage)
                                Text(gift.status.title)
                            }
                            Image(systemName: "chevron.up.chevron.down")
                                .imageScale(.small)
                                .accessibilityHidden(true)
                        }
                        .foregroundStyle(.secondary)
                    } label: {
                        // Without a photo the header shows the status icon; with one, it goes here.
                        if gift.photoData != nil {
                            Label {
                                Text("Status")
                            } icon: {
                                // The menu tints its label like text; the icon keeps the accent color.
                                StatusIcon(status: gift.status, size: 17)
                                    .tint(.accentColor)
                            }
                        } else {
                            Text("Status")
                        }
                    }
                }
                .tint(.primary)
                .accessibilityLabel(Text("Status"))
                .accessibilityValue(Text(gift.status.title))
                OccasionPicker(selection: $gift.occasionChoice)
                // The note is kept when the occasion changes, so show it on its own.
                if gift.occasionChoice != nil, let note = gift.occasionNote, !note.isEmpty {
                    LabeledContent(gift.occasionChoice == .builtIn(.other) ? "Was" : "Details", value: note)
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
                personLinks("Für", to: gift.sortedRecipients)
                personLinks("Gemeinsam mit", to: gift.sortedContributors)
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
        .warmListBackground()
        .onChange(of: gift.status) { _, status in
            bearStage?.play(BearStage.Act(status))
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

    /// One row per person, each leading to their page. `label` stands only next to the first, and the lines
    /// between them are shorter than the one after the last, so the rows read as one list.
    private func personLinks(_ label: LocalizedStringKey, to people: [Person]) -> some View {
        ForEach(Array(people.enumerated()), id: \.element.id) { index, person in
            Button {
                navigation?.open(.person(person))
            } label: {
                HStack(spacing: 10) {
                    // Laid out like `LabeledContent`, which would move the name to the left without a label.
                    if index == 0 {
                        Text(label)
                    }
                    Spacer(minLength: 8)
                    Text(person.name)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                    Image(systemName: "chevron.forward")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Each row says what the person is, for VoiceOver too, e.g. "Für, Ben Wagner".
            .accessibilityLabel(Text(label) + Text(verbatim: ", \(person.name)"))
            .alignmentGuide(.listRowSeparatorLeading) { [isLast = index == people.count - 1] row in
                isLast ? row[.leading] : row.width / 3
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
