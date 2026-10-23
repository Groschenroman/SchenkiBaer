import SwiftData
import SwiftUI

struct ContentView: View {
    @State private var bearStage = BearStage()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            Tab("Geschenke", systemImage: "gift") {
                GiftListView()
                    .overlay(alignment: .bottom) { BearStageView(stage: bearStage) }
            }
            Tab("Personen", systemImage: "person.2") {
                PersonListView()
                    .overlay(alignment: .bottom) { BearStageView(stage: bearStage) }
            }
            Tab("Einstellungen", systemImage: "gearshape") {
                SettingsView()
            }
        }
        .environment(bearStage)
        #if DEBUG
        .task {
            // The showcase gifts' photos can only be drawn once the app has launched.
            if ShowcaseData.isRequested {
                ShowcaseData.addPhotos(in: modelContext)
            }
        }
        #endif
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
