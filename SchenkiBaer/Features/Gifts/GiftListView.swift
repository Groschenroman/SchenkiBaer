import SwiftData
import SwiftUI

struct GiftListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Gift.createdAt, order: .reverse) private var gifts: [Gift]
    /// The statuses switched off in the filter (see `HiddenStatuses`). Kept until the user changes it.
    @AppStorage(HiddenStatuses.storageKey) private var hiddenStatusesText = ""
    @AppStorage(GiftSortOrder.storageKey) private var sortOrder = GiftSortOrder.created
    @AppStorage(GiftSortOrder.descendingKey) private var sortsDescending = false
    @AppStorage(ListLayout.giftsKey) private var layout = ListLayout.list
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var searchText = ""
    /// The gift and people pages open in this tab.
    @State private var navigation = RouteNavigation()
    @State private var isAddingGift = false
    @State private var giftToDelete: Gift?
    /// The row whose status buttons are showing, if any. A row rather than a gift: a gift for two people
    /// has a row under each of them when sorted by person.
    @State private var revealedRow: GiftSection.Entry.ID?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BearStage.self) private var bearStage: BearStage?
    /// Lets a tapped card grow into the gift's page.
    @Namespace private var cardTransition

    private var hiddenStatuses: Set<GiftStatus> {
        HiddenStatuses.decode(hiddenStatusesText)
    }

    private var filteredGifts: [Gift] {
        let hidden = hiddenStatuses
        return gifts.filter { !hidden.contains($0.status) && $0.matches(status: nil, searchText: searchText) }
    }

    private var sections: [GiftSection] {
        GiftListLayout.sections(for: filteredGifts, order: sortOrder, descending: sortsDescending)
    }

    var body: some View {
        NavigationStack(path: navigation.pathBinding) {
            List {
                ForEach(sections) { section in
                    Section {
                        switch layout {
                        case .list:
                            ForEach(section.entries) { entry in
                                row(for: entry)
                            }
                        case .grid:
                            ForEach(section.entries.chunked(into: columns), id: \.first?.id) { entries in
                                tileRow(entries)
                            }
                        }
                    } header: {
                        if let title = section.title {
                            Text(title)
                        }
                    }
                }
                if !filteredGifts.isEmpty {
                    hint
                    WrappingBearScene()
                        .listEndScene()
                }
            }
            .listStyle(.plain)
            // The empty screens have their own bear.
            .bearPeeksWhenPulledDown(isEnabled: !filteredGifts.isEmpty)
            // Any tap in the list or any scrolling puts a revealed row back. The tap gesture is only
            // active while a row is revealed: otherwise it would swallow the taps that open a gift.
            .simultaneousGesture(
                TapGesture().onEnded { hideStatusButtons() },
                including: revealedRow == nil ? .subviews : .all
            )
            .onScrollPhaseChange { _, phase in
                if phase != .idle {
                    hideStatusButtons()
                }
            }
            .onChange(of: searchText) { hideStatusButtons() }
            .onChange(of: hiddenStatusesText) { hideStatusButtons() }
            .onChange(of: sortOrder) { hideStatusButtons() }
            .onChange(of: layout) { hideStatusButtons() }
            .warmListBackground()
            .navigationTitle("Geschenke")
            .routeDestinations(cardTransition: cardTransition)
            .completingSearch(
                text: $searchText,
                prompt: "Geschenke durchsuchen",
                candidates: gifts.flatMap { [$0.title, $0.occasionChoice?.title].compactMap(\.self) + ($0.recipients ?? []).map(\.name) }
            )
            .overlay { emptyState }
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    filterMenu
                    sortMenu
                    ListLayoutButton(layout: $layout)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neues Geschenk", systemImage: "plus") {
                        isAddingGift = true
                    }
                }
            }
            .sheet(isPresented: $isAddingGift) {
                GiftEditView()
            }
            .confirmationDialog(
                "„\(giftToDelete?.title ?? "")“ löschen?",
                isPresented: isConfirmingDelete,
                titleVisibility: .visible,
                presenting: giftToDelete
            ) { gift in
                Button("Löschen", role: .destructive) {
                    modelContext.delete(gift)
                }
            }
        }
        // Only on the list itself; on a gift's or person's page, swiping right goes back.
        .swipesBetweenTabs(isEnabled: navigation.path.isEmpty)
        .environment(navigation)
    }

    private func row(for entry: GiftSection.Entry) -> some View {
        let gift = entry.gift
        let isRevealed = revealedRow == entry.id
        return HStack(spacing: 12) {
            if isRevealed {
                StatusSwipeButtons(current: gift.status) { status in
                    withAnimation(.snappy) {
                        gift.status = status
                        revealedRow = nil
                    }
                    bearStage?.play(BearStage.Act(status))
                }
                .transition(reduceMotion ? .opacity : .move(edge: .leading).combined(with: .opacity))
            }
            NavigationLink(value: Route.gift(gift)) {
                GiftCard(gift: gift, isCompact: isRevealed)
                    .matchedTransitionSource(id: gift.persistentModelID, in: cardTransition)
            }
            // The card speaks for itself, without an arrow next to it.
            .navigationLinkIndicatorVisibility(.hidden)
            .overlay {
                // While the buttons show, tapping the gift puts the row back instead of opening it.
                if isRevealed {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { hideStatusButtons() }
                }
            }
        }
        .cardRow()
        .gesture(
            StatusSwipeGesture(isRevealed: isRevealed) { action in
                switch action {
                case .reveal: withAnimation(.snappy) { revealedRow = entry.id }
                case .hide: hideStatusButtons()
                }
            }
        )
        .swipeActions {
            if !isRevealed {
                // No destructive role: that would remove the row before the user confirms.
                Button("Löschen", systemImage: "trash") {
                    giftToDelete = gift
                }
                .tint(.red)
            }
        }
        // VoiceOver can't do the custom swipe, so it offers each other status as an action.
        .accessibilityActions {
            ForEach(GiftStatus.allCases.filter { $0 != gift.status }) { status in
                Button {
                    gift.status = status
                    bearStage?.play(BearStage.Act(status))
                } label: {
                    Text("Status: \(Text(status.title))")
                }
            }
        }
    }

    private var columns: Int { ListLayout.columns(for: dynamicTypeSize) }

    /// One row of the grid: as many tiles as fit side by side, all as high as the highest.
    private func tileRow(_ entries: [GiftSection.Entry]) -> some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(entries) { entry in
                tile(for: entry.gift)
            }
            // The last row keeps the tiles' width when it isn't full.
            ForEach(entries.count..<columns, id: \.self) { _ in
                Color.clear
                    .frame(maxWidth: .infinity)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .cardRow()
    }

    /// A tile opens the gift's page; held, it offers the statuses and deleting.
    private func tile(for gift: Gift) -> some View {
        Button {
            navigation.pathBinding.wrappedValue = navigation.path + [.gift(gift)]
        } label: {
            GiftTile(gift: gift)
                .frame(maxHeight: .infinity, alignment: .top)
                .matchedTransitionSource(id: gift.persistentModelID, in: cardTransition)
        }
        // A button of its own in the list's row, which holds two.
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .contextMenu {
            Picker("Status", selection: statusBinding(for: gift)) {
                ForEach(GiftStatus.allCases) { status in
                    status.label.tag(status)
                }
            }
            .pickerStyle(.inline)
            Button("Löschen", systemImage: "trash", role: .destructive) {
                giftToDelete = gift
            }
        }
        .accessibilityActions {
            ForEach(GiftStatus.allCases.filter { $0 != gift.status }) { status in
                Button {
                    gift.status = status
                    bearStage?.play(BearStage.Act(status))
                } label: {
                    Text("Status: \(Text(status.title))")
                }
            }
            Button("Löschen") {
                giftToDelete = gift
            }
        }
    }

    private func statusBinding(for gift: Gift) -> Binding<GiftStatus> {
        Binding {
            gift.status
        } set: { status in
            guard status != gift.status else { return }
            withAnimation(.snappy) {
                gift.status = status
            }
            bearStage?.play(BearStage.Act(status))
        }
    }

    /// A quiet reminder below the cards of what swiping, or in the grid holding, does. VoiceOver users change
    /// and delete through the cards' actions instead, so it's hidden from them.
    private var hint: some View {
        VStack(spacing: 6) {
            switch layout {
            case .list:
                Label("Nach rechts wischen, um den Status zu ändern", systemImage: "arrow.right")
                Label("Nach links wischen, um zu löschen", systemImage: "arrow.left")
            case .grid:
                Label("Lange drücken, um den Status zu ändern oder zu löschen", systemImage: "hand.tap")
            }
        }
        .labelStyle(SpacedLabelStyle(spacing: 6))
        .font(.footnote)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        // A row like the cards, but swiping on it changes tabs like the background does.
        .swipesBetweenTabs()
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .accessibilityHidden(true)
    }

    private func hideStatusButtons() {
        guard revealedRow != nil else { return }
        withAnimation(.snappy) {
            revealedRow = nil
        }
    }

    /// A checkmark for each status: all are on at first, and switching some off hides their gifts. The menu
    /// stays open, so several can be switched in one go.
    private var filterMenu: some View {
        Menu {
            Section("Status") {
                ForEach(GiftStatus.allCases) { status in
                    Toggle(isOn: isShown(status)) {
                        status.label
                    }
                    .menuActionDismissBehavior(.disabled)
                }
            }
            if !hiddenStatuses.isEmpty {
                Button("Alle anzeigen", systemImage: "checklist.checked") {
                    hiddenStatusesText = ""
                }
            }
        } label: {
            Label(
                "Filter",
                systemImage: hiddenStatuses.isEmpty
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
        .accessibilityValue(filterDescription)
    }

    private func isShown(_ status: GiftStatus) -> Binding<Bool> {
        Binding {
            !hiddenStatuses.contains(status)
        } set: { isShown in
            var hidden = hiddenStatuses
            if isShown { hidden.remove(status) } else { hidden.insert(status) }
            withAnimation(.snappy) {
                hiddenStatusesText = HiddenStatuses.encode(hidden)
            }
        }
    }

    /// E.g. "Alle" or "Idee und Bereit", for VoiceOver.
    private var filterDescription: Text {
        let shown = GiftStatus.allCases.filter { !hiddenStatuses.contains($0) }
        if shown.count == GiftStatus.allCases.count { return Text("Alle") }
        if shown.isEmpty { return Text("Keiner") }
        return Text(shown.map { String(localized: $0.title) }.formatted(.list(type: .and)))
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sortieren nach", selection: $sortOrder.animation(.snappy)) {
                ForEach(GiftSortOrder.allCases) { order in
                    Text(order.title).tag(order)
                }
            }
            if sortOrder.isAlphabetical {
                Picker("Reihenfolge", selection: $sortsDescending.animation(.snappy)) {
                    Text("A–Z").tag(false)
                    Text("Z–A").tag(true)
                }
            }
        } label: {
            Label("Sortieren", systemImage: "arrow.up.arrow.down")
        }
        .accessibilityValue(Text(sortOrder.title))
    }

    @ViewBuilder
    private var emptyState: some View {
        if gifts.isEmpty {
            ContentUnavailableView {
                BearLabel(title: Text("Noch keine Geschenkideen"), scene: .gifts)
            } description: {
                Text("Halte Ideen fest, sobald sie dir einfallen.")
            } actions: {
                Button("Geschenk hinzufügen") {
                    isAddingGift = true
                }
                .buttonStyle(.borderedProminent)
                // White text would be too faint on the light dark-mode accent color.
                .foregroundStyle(Color(.systemBackground))
            }
        } else if filteredGifts.isEmpty, !searchText.isEmpty {
            SearchWithoutResults(searchText: searchText)
        } else if hiddenStatuses.isSuperset(of: GiftStatus.allCases) {
            // Nothing can show: the pondering bear from the empty list.
            ContentUnavailableView {
                BearLabel(title: Text("Kein Status ausgewählt"), scene: .gifts)
            } description: {
                Text("Wähle im Filter mindestens einen Status aus.")
            } actions: {
                Button("Alle anzeigen") {
                    hiddenStatusesText = ""
                }
            }
        } else if filteredGifts.isEmpty {
            ContentUnavailableView {
                BearLabel(
                    title: Text(hiddenStatuses.count == GiftStatus.allCases.count - 1
                        ? "Keine Geschenke mit diesem Status"
                        : "Keine Geschenke mit diesen Status"),
                    scene: .noMatches
                )
            } actions: {
                Button("Alle anzeigen") {
                    hiddenStatusesText = ""
                }
            }
        }
    }

    private var isConfirmingDelete: Binding<Bool> {
        Binding {
            giftToDelete != nil
        } set: {
            if !$0 { giftToDelete = nil }
        }
    }
}

#Preview {
    GiftListView()
        .modelContainer(PreviewData.container)
}

#Preview("Leer") {
    GiftListView()
        .modelContainer(for: AppSchema.models, inMemory: true)
}
