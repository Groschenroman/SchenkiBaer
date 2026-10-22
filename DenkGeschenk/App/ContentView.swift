import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Geschenke", systemImage: "gift") {
                GiftListView()
            }
            Tab("Personen", systemImage: "person.2") {
                // Replaced by the person screens in step 3.
                ContentUnavailableView("Personen folgen bald", systemImage: "person.2")
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
