import SwiftData
import SwiftUI

@main
struct DenkGeschenkApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Gift.self, Person.self])
    }
}
