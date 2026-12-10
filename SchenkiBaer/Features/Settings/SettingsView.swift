import SwiftUI

struct SettingsView: View {
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.default
    @State private var isManagingOccasions = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Erscheinungsbild", selection: $appearance) {
                        ForEach(Appearance.allCases) { appearance in
                            Label {
                                Text(appearance.title)
                            } icon: {
                                Image(systemName: appearance.systemImage)
                            }
                            .tag(appearance)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Erscheinungsbild")
                } footer: {
                    Text("„Automatisch“ folgt der Einstellung deines iPhones.")
                }

                ReminderSettingsSection()

                Section {
                    Button("Anlässe verwalten", systemImage: "arrow.up.arrow.down") {
                        isManagingOccasions = true
                    }
                }
            }
            .warmListBackground()
            .navigationTitle("Einstellungen")
            .sheet(isPresented: $isManagingOccasions) {
                OccasionsView()
            }
        }
        .swipesBetweenTabs()
    }
}

#Preview {
    SettingsView()
        .modelContainer(PreviewData.container)
}
