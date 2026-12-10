import SwiftData
import SwiftUI

struct ContentView: View {
    @State private var bearStage = BearStage()
    @State private var tab = AppTab.gifts
    /// How far the current tab's page is moved sideways while swiping to the neighboring tab.
    @State private var slide: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext
    @Query private var people: [Person]
    /// The what's-new slideshow, or its reminders page alone, when it's showing.
    @State private var whatsNew: WhatsNewSheet?

    private enum WhatsNewSheet: Identifiable {
        case slideshow, remindersOnly
        var id: Self { self }
    }

    var body: some View {
        GeometryReader { geometry in
            TabView(selection: $tab) {
                Tab("Geschenke", systemImage: "gift", value: AppTab.gifts) {
                    GiftListView()
                        .overlay(alignment: .bottom) { BearStageView(stage: bearStage) }
                        .offset(x: slide)
                }
                Tab("Personen", systemImage: "person.2", value: AppTab.people) {
                    PersonListView()
                        .overlay(alignment: .bottom) { BearStageView(stage: bearStage) }
                        .offset(x: slide)
                }
                Tab("Einstellungen", systemImage: "gearshape", value: AppTab.settings) {
                    SettingsView()
                        .offset(x: slide)
                }
            }
            .environment(\.tabSwiping, swiping(width: geometry.size.width))
        }
        .environment(bearStage)
        .onAppear {
            if BearStageView.heldTime != nil {
                bearStage.play(.blush)
            }
            let hasGifts = ((try? modelContext.fetchCount(FetchDescriptor<Gift>())) ?? 0) > 0
            if WhatsNew.isDue(hasData: hasGifts || !people.isEmpty) {
                whatsNew = .slideshow
            }
        }
        // A new user who saves the first birthday is offered reminders, once the form has closed.
        .onChange(of: people.contains { $0.birthday != nil }) { _, hasBirthday in
            guard WhatsNew.reminderPromptIsDue(hasBirthday: hasBirthday) else { return }
            Task {
                try? await Task.sleep(for: .seconds(0.8))
                whatsNew = .remindersOnly
            }
        }
        .sheet(item: $whatsNew) { sheet in
            WhatsNewView(remindersOnly: sheet == .remindersOnly)
        }
        // Coming to the front, the reminders catch up with the date; going to the back, with the changes made.
        .onChange(of: scenePhase) { _, phase in
            if phase != .inactive {
                Task { await ReminderScheduler.refresh(in: modelContext) }
            }
        }
    }

    /// Swiping left goes to the tab on the right, swiping right to the one on the left. The page follows the
    /// finger, resisting where there's no tab to go to; let go far or fast enough, and it slides out while the
    /// next tab's page slides in. With Reduce Motion the tab just changes.
    private func swiping(width: CGFloat) -> TabSwiping {
        TabSwiping { translation in
            guard !reduceMotion else { return }
            slide = neighbor(for: translation) == nil ? translation / 4 : translation
        } onEnd: { translation, velocity in
            let projected = translation + velocity * 0.2
            guard abs(projected) > width / 3, let next = neighbor(for: translation) else {
                withAnimation(.snappy) { slide = 0 }
                return
            }
            guard !reduceMotion else {
                tab = next
                return
            }
            let direction: CGFloat = translation < 0 ? -1 : 1
            withAnimation(.easeIn(duration: 0.15)) {
                slide = direction * width
            }
            // After a fixed time rather than in the animation's completion, which doesn't always come.
            Task {
                try? await Task.sleep(for: .seconds(0.15))
                tab = next
                slide = -direction * width
                withAnimation(.snappy(duration: 0.3)) {
                    slide = 0
                }
            }
        }
    }

    /// The tab a swipe heads for: right of the current one for a swipe to the left, and the other way round.
    private func neighbor(for translation: CGFloat) -> AppTab? {
        AppTab(rawValue: tab.rawValue + (translation < 0 ? 1 : -1))
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
