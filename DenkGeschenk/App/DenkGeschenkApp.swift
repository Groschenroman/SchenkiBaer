import SwiftData
import SwiftUI

@main
struct DenkGeschenkApp: App {
    let container: ModelContainer = {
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
        }
        .modelContainer(container)
    }
}
