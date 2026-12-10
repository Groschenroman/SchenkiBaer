import SwiftData
import SwiftUI

/// The reminders in the settings: one switch for all, how long before, at what time, and which occasions.
struct ReminderSettingsSection: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(ReminderSettings.enabledKey) private var isEnabled = false
    @AppStorage(ReminderSettings.leadDaysKey) private var leadDays = ReminderSettings.defaultLeadDays
    /// Minutes after midnight.
    @AppStorage(ReminderSettings.timeKey) private var time = ReminderSettings.defaultTime
    @AppStorage(ReminderSettings.mutedKey) private var mutedText = ""
    /// `false` when notifications are off for the app in the iPhone's settings.
    @State private var isAllowed = true
    @State private var isShowingDenied = false

    var body: some View {
        Section {
            Toggle(isOn: enabledBinding) {
                Label("An Termine erinnern", systemImage: "bell")
            }
            if isEnabled {
                Picker("Zeitpunkt", selection: $leadDays) {
                    ForEach(ReminderSettings.leadDayChoices, id: \.self) { days in
                        Text(ReminderSettings.leadTitle(days: days)).tag(days)
                    }
                }
                DatePicker("Uhrzeit", selection: timeBinding, displayedComponents: .hourAndMinute)
                NavigationLink {
                    ReminderOccasionsView()
                } label: {
                    LabeledContent("Anlässe") {
                        Text(mutedText.isEmpty ? "Alle" : "Ausgewählte")
                    }
                }
            }
        } header: {
            Text("Erinnerungen")
        } footer: {
            if isEnabled, !isAllowed {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Mitteilungen sind für SchenkiBär in den iPhone-Einstellungen ausgeschaltet.")
                    Button("Einstellungen öffnen", action: ReminderScheduler.openNotificationSettings)
                        .font(.footnote.weight(.semibold))
                }
            } else {
                Text("SchenkiBär erinnert dich an alle Geburtstage und an Anlässe mit Datum, für die noch Geschenke offen sind.")
            }
        }
        .task(id: scenePhase) {
            isAllowed = await ReminderScheduler.isAllowed()
        }
        .onChange(of: leadDays) { refresh() }
        .onChange(of: time) { refresh() }
        .onChange(of: mutedText) { refresh() }
        .alert("Mitteilungen sind ausgeschaltet", isPresented: $isShowingDenied) {
            Button("Einstellungen öffnen", action: ReminderScheduler.openNotificationSettings)
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Damit SchenkiBär dich erinnern kann, erlaube Mitteilungen in den iPhone-Einstellungen.")
        }
    }

    /// The time of day as a date today, for the time picker.
    private var timeBinding: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: time / 60, minute: time % 60, second: 0, of: .now) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            time = (parts.hour ?? 10) * 60 + (parts.minute ?? 0)
        }
    }

    /// Turning reminders on asks iOS for permission first; without it, the switch stays off.
    private var enabledBinding: Binding<Bool> {
        Binding {
            isEnabled
        } set: { isOn in
            guard isOn else {
                isEnabled = false
                refresh()
                return
            }
            Task {
                let granted = await ReminderScheduler.requestPermission()
                isAllowed = granted
                withAnimation { isEnabled = granted }
                if !granted { isShowingDenied = true }
                refresh()
            }
        }
    }

    private func refresh() {
        Task { await ReminderScheduler.refresh(in: modelContext) }
    }
}

/// Reminders on or off for each occasion, and for all at once.
struct ReminderOccasionsView: View {
    @AppStorage(ReminderSettings.mutedKey) private var mutedText = ""
    @AppStorage(OccasionOrder.storageKey) private var builtInOrderText = ""
    @Query private var customOccasions: [CustomOccasion]

    private var muted: Set<String> {
        ReminderSettings.decodeMuted(mutedText)
    }

    private var allKeys: [String] {
        Occasion.allCases.filter { $0 != .other }.map { ReminderOccasion.builtIn($0).key }
            + customOccasions.map { reminderOccasion(for: $0).key }
            + [ReminderOccasion.builtIn(.other).key, ReminderOccasion.none.key]
    }

    var body: some View {
        List {
            Section {
                Button("Alle einschalten", systemImage: "bell") {
                    mutedText = ""
                }
                .disabled(muted.isEmpty)
                Button("Alle ausschalten", systemImage: "bell.slash") {
                    mutedText = ReminderSettings.encodeMuted(Set(allKeys))
                }
                .disabled(Set(allKeys).isSubset(of: muted))
            }

            builtInSection("Persönlich", category: .personal)
            builtInSection("Feiertage", category: .holiday)

            if !customOccasions.isEmpty {
                Section("Eigene") {
                    ForEach(OccasionOrder.custom(customOccasions)) { occasion in
                        toggle(reminderOccasion(for: occasion)) {
                            Text(occasion.name)
                        }
                    }
                }
            }

            Section {
                toggle(.builtIn(.other)) {
                    Text(Occasion.other.title)
                }
                toggle(.none) {
                    Text("Ohne Anlass")
                }
            } footer: {
                Text("Andere Anlässe als Geburtstage und Feiertage erinnern, sobald ein offenes Geschenk dafür ein Datum hat.")
            }
        }
        .warmListBackground()
        .navigationTitle("Anlässe")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func builtInSection(_ title: LocalizedStringKey, category: Occasion.Category) -> some View {
        Section(title) {
            ForEach(OccasionOrder.builtIn(in: category, savedOrder: OccasionOrder.decode(builtInOrderText))) { occasion in
                toggle(.builtIn(occasion)) {
                    Text(occasion.title)
                }
            }
        }
    }

    private func toggle(_ occasion: ReminderOccasion, @ViewBuilder label: () -> some View) -> some View {
        Toggle(isOn: Binding {
            !muted.contains(occasion.key)
        } set: { isOn in
            var keys = muted
            if isOn { keys.remove(occasion.key) } else { keys.insert(occasion.key) }
            mutedText = ReminderSettings.encodeMuted(keys)
        }, label: label)
    }

    private func reminderOccasion(for occasion: CustomOccasion) -> ReminderOccasion {
        .custom(name: occasion.name, createdAt: occasion.createdAt)
    }
}

#Preview {
    NavigationStack {
        Form {
            ReminderSettingsSection()
        }
    }
    .modelContainer(PreviewData.container)
}
