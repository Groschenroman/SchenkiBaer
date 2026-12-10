import SwiftData
import SwiftUI

@main
struct SchenkiBaerApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.default

    let container: ModelContainer = {
        #if DEBUG
        // UI tests get fresh samples in memory, so they never touch the real gifts.
        if CommandLine.arguments.contains("-uiTesting") {
            // Every UI test starts with the lists unfiltered, in their usual order and as lists, whatever an earlier
            // one chose.
            for key in [HiddenStatuses.storageKey, GiftSortOrder.storageKey, GiftSortOrder.descendingKey,
                        ListLayout.giftsKey, ListLayout.peopleKey] {
                UserDefaults.standard.removeObject(forKey: key)
            }
            let container = try! ModelContainer(
                for: Schema(AppSchema.models),
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            // "-noSamples" starts empty instead, to see the empty screens; "-showcase" fills in the richer
            // samples for the App Store screenshots.
            if ShowcaseData.isRequested {
                ShowcaseData.insert(into: container.mainContext)
            } else if !CommandLine.arguments.contains("-noSamples") {
                PreviewData.insertSamples(into: container.mainContext)
            }
            AvatarHues.assignMissing(in: container.mainContext)
            return container
        }
        #endif
        let container = try! ModelContainer(for: Schema(AppSchema.models))
        LegacyRecipients.move(in: container.mainContext)
        #if DEBUG
        // Launch with "-sampleData" (Xcode: Product > Scheme > Edit Scheme > Arguments) to fill an empty store with samples.
        if CommandLine.arguments.contains("-sampleData"),
           (try? container.mainContext.fetchCount(FetchDescriptor<Gift>())) == 0 {
            PreviewData.insertSamples(into: container.mainContext)
        }
        #endif
        AvatarHues.assignMissing(in: container.mainContext)
        return container
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .fontDesign(.rounded)
                .preferredColorScheme(appearance.colorScheme)
        }
        .modelContainer(container)
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    // UIKit work has to wait until launch: done earlier, e.g. in the app's `init`, it stops the accent color from loading.
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        Typography.useRoundedNavigationTitles()
        return true
    }
}
