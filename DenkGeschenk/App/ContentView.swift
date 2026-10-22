import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Geschenke", systemImage: "gift") {
                GiftListView()
            }
            Tab("Personen", systemImage: "person.2") {
                PersonListView()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
