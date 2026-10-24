import SwiftData
import SwiftUI

struct PersonDetailView: View {
    let person: Person
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(RouteNavigation.self) private var navigation: RouteNavigation?
    @State private var isEditing = false
    @State private var isConfirmingDelete = false
    @State private var isAddingGift = false
    @State private var isAssigningGift = false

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
            // Avatar and name in separate rows: a list row is one element for assistive technologies,
            // and the name should stand on its own rather than together with the decorative avatar.
            Section {
                PersonAvatar(person: person, size: 96)
                    .frame(maxWidth: .infinity)
                Text(person.name)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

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

            giftSections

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
        .warmListBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Bearbeiten") {
                isEditing = true
            }
        }
        .sheet(isPresented: $isEditing) {
            PersonEditView(person: person)
        }
        .sheet(isPresented: $isAddingGift) {
            GiftEditView(recipient: person)
        }
        .sheet(isPresented: $isAssigningGift) {
            AssignGiftView(person: person)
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

    @ViewBuilder
    private var giftSections: some View {
        Section("Geschenkideen") {
            ForEach(person.openGifts) { gift in
                giftLink(gift)
            }
            Button("Geschenkidee hinzufügen", systemImage: "plus") {
                isAddingGift = true
            }
            Button("Bestehendes Geschenk zuordnen", systemImage: "link") {
                isAssigningGift = true
            }
        }

        ForEach(person.givenGiftsByYear, id: \.year) { group in
            // `String(year)` so the year isn't formatted as "2.025".
            Section("Verschenkt \(String(group.year))") {
                ForEach(group.gifts) { gift in
                    giftLink(gift)
                }
            }
        }

        if let contributed = person.contributedGifts, !contributed.isEmpty {
            Section("Schenkt mit") {
                ForEach(contributed.sorted { $0.createdAt > $1.createdAt }) { gift in
                    leftwardLink(to: gift) {
                        GiftRow(gift: gift)
                    }
                    .swipeActions {
                        unassignButton {
                            gift.contributors = (gift.contributors ?? []).filter { $0 != person }
                        }
                    }
                }
            }
        }
    }

    private func giftLink(_ gift: Gift) -> some View {
        leftwardLink(to: gift) {
            GiftRow(gift: gift, showsRecipient: false)
        }
        // Takes the gift off this person's page; the gift itself stays.
        .swipeActions {
            unassignButton {
                gift.recipients = (gift.recipients ?? []).filter { $0 != person }
            }
        }
    }

    /// A row leading to a gift's page, with an arrow to the left: the gift slides in from the left.
    private func leftwardLink(to gift: Gift, @ViewBuilder label: () -> some View) -> some View {
        Button {
            navigation?.openLeftward(.gift(gift))
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "chevron.left")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
                label()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func unassignButton(action: @escaping () -> Void) -> some View {
        Button("Zuordnung entfernen", systemImage: "person.badge.minus") {
            withAnimation {
                action()
            }
        }
        .tint(.orange)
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
