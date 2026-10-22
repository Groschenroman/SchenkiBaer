import SwiftData
import SwiftUI

@main
struct DenkGeschenkApp: App {
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.default

    let container: ModelContainer = {
        #if DEBUG
        // UI tests get fresh samples in memory, so they never touch the real gifts.
        if CommandLine.arguments.contains("-uiTesting") {
            let container = try! ModelContainer(
                for: Schema(AppSchema.models),
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            PreviewData.insertSamples(into: container.mainContext)
            return container
        }
        #endif
        let container = try! ModelContainer(for: Schema(AppSchema.models))
        #if DEBUG
        // Launch with "-sampleData" (Xcode: Product > Scheme > Edit Scheme > Arguments) to fill an empty store with samples.
        if CommandLine.arguments.contains("-sampleData"),
           (try? container.mainContext.fetchCount(FetchDescriptor<Gift>())) == 0 {
            PreviewData.insertSamples(into: container.mainContext)
        }
        #endif
        return container
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(appearance.colorScheme)
        }
        .modelContainer(container)
    }
}
