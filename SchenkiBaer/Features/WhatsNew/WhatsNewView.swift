import SwiftData
import SwiftUI

/// The slideshow of what's new in this version, swiped through page by page. The last page offers reminders.
/// With `remindersOnly`, it's just that page, for new users who saved their first birthday.
struct WhatsNewView: View {
    var remindersOnly = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var page = 0

    private var pages: [Page] {
        remindersOnly ? [.reminders] : Page.allCases
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if !remindersOnly, page < pages.count - 1 {
                    Button("Überspringen") {
                        withAnimation { page = pages.count - 1 }
                    }
                }
            }
            .frame(height: 44)
            .padding(.horizontal)

            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    PageView(page: page, finish: finish)
                        .tag(index)
                }
            }
            // Dots of its own: the system's white ones vanish on the light background.
            .tabViewStyle(.page(indexDisplayMode: .never))

            if !remindersOnly {
                pageDots
            }

            if pages[page] != .reminders {
                Button {
                    withAnimation { page += 1 }
                } label: {
                    Text("Weiter")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                // White text would be too faint on the light dark-mode accent color.
                .foregroundStyle(Color(.systemBackground))
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
        .background(Color.appBackground)
        .interactiveDismissDisabled()
        .onAppear {
            UserDefaults.standard.set(WhatsNew.version, forKey: WhatsNew.seenKey)
            UserDefaults.standard.set(true, forKey: WhatsNew.reminderPromptKey)
        }
    }

    private var pageDots: some View {
        HStack(spacing: 8) {
            ForEach(pages.indices, id: \.self) { index in
                Circle()
                    .fill(index == page ? Color.accentColor : Color.secondary.opacity(0.35))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement()
        .accessibilityLabel(Text("Seite \(page + 1) von \(pages.count)"))
    }

    /// Closes the slideshow; with `turnOnReminders`, asks iOS for permission first.
    private func finish(turnOnReminders: Bool) {
        Task {
            if turnOnReminders, await ReminderScheduler.requestPermission() {
                await ReminderScheduler.refresh(in: modelContext)
            }
            dismiss()
        }
    }

    enum Page: CaseIterable {
        case welcome, dates, listOptions, quantity, bear, reminders

        var title: LocalizedStringResource {
            switch self {
            case .welcome: "Neu in SchenkiBär"
            case .dates: "Termine ganz von selbst"
            case .listOptions: "Filtern und sortieren"
            case .quantity: "Mehrere Stück"
            case .bear: "Mehr Bär"
            case .reminders: "Nichts mehr verpassen"
            }
        }

        var text: LocalizedStringResource {
            switch self {
            case .welcome:
                "Ein paar Dinge sind dazugekommen. Wisch dich durch, es dauert nicht lange."
            case .dates:
                "Weihnachten, Chanukka, Zuckerfest und die anderen Feiertage bekommen ihr nächstes Datum automatisch, Geburtstagsgeschenke den Geburtstag der beschenkten Person."
            case .listOptions:
                "Blende beliebige Status aus, sortiere nach dem nächsten Termin, nach Person oder nach Anlass, und zeig Geschenke und Personen als Liste oder als Kacheln. SchenkiBär merkt sich deine Wahl."
            case .quantity:
                "Drei Paar Socken? Gib eine Menge an, und SchenkiBär rechnet den Gesamtpreis aus."
            case .bear:
                "Geschenke ohne Foto zeigen den Bären in der Pose ihres Status, offene Geschenke leuchten dezent, und am Ende der Listen wartet eine kleine Szene."
            case .reminders:
                "SchenkiBär kann dich an Geburtstage und Anlässe erinnern, zum Beispiel eine Woche vorher um 10 Uhr. Wann genau und für welche Anlässe, wählst du in den Einstellungen."
            }
        }
    }

    private struct PageView: View {
        let page: Page
        let finish: (Bool) -> Void
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize

        var body: some View {
            ScrollView {
                VStack(spacing: 20) {
                    illustration
                        .frame(height: dynamicTypeSize.isAccessibilitySize ? 140 : 240)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                    Text(page.title)
                        .font(.title.bold())
                        .multilineTextAlignment(.center)
                    Text(page.text)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    if page == .reminders {
                        reminderButtons
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }

        @ViewBuilder
        private var illustration: some View {
            switch page {
            case .welcome:
                BearFigure(pose: BearPoseCatalog.clasped)
            case .dates:
                BirthdayBear()
            case .listOptions:
                VStack(spacing: 10) {
                    ForEach(GiftStatus.allCases.prefix(4)) { status in
                        HStack(spacing: 12) {
                            StatusIcon(status: status, size: 22)
                                .frame(width: 30)
                            Text(status.title)
                            Spacer()
                            Image(systemName: status == .ordered ? "circle" : "checkmark.circle.fill")
                                .foregroundStyle(Color.accentColor)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.cardBackground, in: .rect(cornerRadius: 12))
                    }
                }
                .frame(maxWidth: 280)
                .accessibilityHidden(true)
            case .quantity:
                HStack(alignment: .bottom, spacing: -30) {
                    ForEach(0..<3) { index in
                        BearFigure(pose: BearPoseCatalog.holdingPresent)
                            .scaleEffect(index == 1 ? 1 : 0.8, anchor: .bottom)
                            .zIndex(index == 1 ? 1 : 0)
                    }
                }
            case .bear:
                // The bear in each status's pose, as on the cards of gifts without a photo: three, then two.
                let statuses = Array(GiftStatus.allCases)
                VStack(spacing: 10) {
                    ForEach(statuses.chunked(into: 3), id: \.first) { row in
                        HStack(spacing: 10) {
                            ForEach(row) { status in
                                // Smaller and without names at the largest text sizes, where the picture is lower.
                                StatusTile(status: status, isSmall: dynamicTypeSize.isAccessibilitySize)
                            }
                        }
                    }
                }
                .accessibilityHidden(true)
            case .reminders:
                BearFigure(pose: BearPoseCatalog.openPaws)
            }
        }

        /// One status's bear on its color, with the status's name below.
        private struct StatusTile: View {
            let status: GiftStatus
            var isSmall = false

            var body: some View {
                let size: CGFloat = isSmall ? 60 : 84
                VStack(spacing: 4) {
                    StatusBear(status: status, framing: .upperBody)
                        .frame(width: size, height: size)
                        .background(StatusBackground(status: status))
                        .clipShape(.rect(cornerRadius: isSmall ? 10 : 14))
                    if !isSmall {
                        Text(status.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(width: size)
            }
        }

        private var reminderButtons: some View {
            VStack(spacing: 12) {
                Button {
                    finish(true)
                } label: {
                    Label("Erinnerungen einschalten", systemImage: "bell")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                // White text would be too faint on the light dark-mode accent color.
                .foregroundStyle(Color(.systemBackground))
                Button("Jetzt nicht") {
                    finish(false)
                }
                .controlSize(.large)
            }
            .padding(.top, 8)
        }
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            WhatsNewView()
        }
        .modelContainer(PreviewData.container)
}
