import SwiftData
import SwiftUI

struct ContentView: View {
    @State private var bearStage = BearStage()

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
        .onAppear {
            if BearStageView.heldTime != nil {
                bearStage.play(.blush)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
