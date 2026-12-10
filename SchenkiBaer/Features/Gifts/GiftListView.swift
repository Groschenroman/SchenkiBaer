import SwiftData
import SwiftUI

struct GiftListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Gift.createdAt, order: .reverse) private var gifts: [Gift]
    @State private var statusFilter: GiftStatus?
    @State private var searchText = ""
    /// The gift and people pages open in this tab.
    @State private var navigation = RouteNavigation()
    @State private var isAddingGift = false
    @State private var giftToDelete: Gift?
    /// The gift whose status buttons are showing, if any.
    @State private var revealedGift: Gift?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BearStage.self) private var bearStage: BearStage?
    /// Lets a tapped card grow into the gift's page.
    @Namespace private var cardTransition

    private var filteredGifts: [Gift] {
        gifts.filter { $0.matches(status: statusFilter, searchText: searchText) }
    }

    var body: some View {
        NavigationStack(path: navigation.pathBinding) {
            List {
                ForEach(filteredGifts) { gift in
                    row(for: gift)
                }
                if !filteredGifts.isEmpty {
                    swipeHint
                }
            }
            .listStyle(.plain)
            // The empty screens have their own bear.
            .bearPeeksWhenPulledDown(isEnabled: !filteredGifts.isEmpty)
            // Any tap in the list or any scrolling puts a revealed row back. The tap gesture is only
            // active while a row is revealed: otherwise it would swallow the taps that open a gift.
            .simultaneousGesture(
                TapGesture().onEnded { hideStatusButtons() },
                including: revealedGift == nil ? .subviews : .all
            )
            .onScrollPhaseChange { _, phase in
                if phase != .idle {
                    hideStatusButtons()
                }
            }
            .onChange(of: searchText) { hideStatusButtons() }
            .onChange(of: statusFilter) { hideStatusButtons() }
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
                ToolbarItem(placement: .topBarLeading) {
                    filterMenu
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

    private func row(for gift: Gift) -> some View {
        let isRevealed = revealedGift == gift
        return HStack(spacing: 12) {
            if isRevealed {
                StatusSwipeButtons(current: gift.status) { status in
                    withAnimation(.snappy) {
                        gift.status = status
                        revealedGift = nil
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
                case .reveal: withAnimation(.snappy) { revealedGift = gift }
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

    /// A quiet reminder below the cards of what swiping does. VoiceOver users change and delete through the
    /// cards' actions instead, so it's hidden from them.
    private var swipeHint: some View {
        VStack(spacing: 6) {
            Label("Nach rechts wischen, um den Status zu ändern", systemImage: "arrow.right")
            Label("Nach links wischen, um zu löschen", systemImage: "arrow.left")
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
        guard revealedGift != nil else { return }
        withAnimation(.snappy) {
            revealedGift = nil
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Status", selection: $statusFilter) {
                Text("Alle").tag(GiftStatus?.none)
                ForEach(GiftStatus.allCases) { status in
                    status.label.tag(Optional(status))
                }
            }
        } label: {
            Label(
                "Filter",
                systemImage: statusFilter == nil
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
        .accessibilityValue(statusFilter.map { Text($0.title) } ?? Text("Alle"))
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
        } else if filteredGifts.isEmpty {
            ContentUnavailableView {
                BearLabel(title: Text("Keine Geschenke mit diesem Status"), scene: .noMatches)
            } actions: {
                Button("Alle anzeigen") {
                    statusFilter = nil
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
