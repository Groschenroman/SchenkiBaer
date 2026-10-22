import Foundation
import SwiftData
import Testing
@testable import DenkGeschenk

@MainActor
struct OccasionTests {
    @Test func choosingACustomOccasionClearsTheBuiltInOne() throws {
        let context = try makeContext()
        let schoolStart = CustomOccasion(name: "Schulanfang")
        let gift = Gift(title: "Schultüte")
        context.insert(schoolStart)
        context.insert(gift)

        gift.occasionChoice = .builtIn(.birthday)
        #expect(gift.occasion == .birthday)

        gift.occasionChoice = .custom(schoolStart)
        #expect(gift.occasion == nil)
        #expect(gift.customOccasion === schoolStart)
        #expect(schoolStart.gifts?.contains(gift) == true)

        gift.occasionChoice = .builtIn(.easter)
        #expect(gift.customOccasion == nil)

        gift.occasionChoice = nil
        #expect(gift.occasion == nil)
    }

    @Test func deletingACustomOccasionKeepsItsGifts() throws {
        let context = try makeContext()
        let schoolStart = CustomOccasion(name: "Schulanfang")
        let gift = Gift(title: "Schultüte")
        context.insert(schoolStart)
        context.insert(gift)
        gift.occasionChoice = .custom(schoolStart)
        try context.save()

        context.delete(schoolStart)
        try context.save()

        #expect(try context.fetch(FetchDescriptor<Gift>()).count == 1)
        #expect(gift.occasionChoice == nil)
    }

    @Test func occasionTextUsesTheCustomName() throws {
        let context = try makeContext()
        let schoolStart = CustomOccasion(name: "Schulanfang")
        let gift = Gift(title: "Schultüte")
        context.insert(schoolStart)
        context.insert(gift)
        gift.occasionChoice = .custom(schoolStart)
        #expect(gift.occasionText == "Schulanfang")

        gift.occasionNote = "Klasse 1"
        #expect(gift.occasionText == "Schulanfang · Klasse 1")
        #expect(gift.matches(status: nil, searchText: "schulanf"))
    }

    @Test func existingFindsBuiltInAndCustomOccasionsIgnoringCase() {
        let schoolStart = CustomOccasion(name: "Schulanfang")
        let easter = String(localized: Occasion.easter.title)

        #expect(OccasionChoice.existing(named: "  \(easter.uppercased()) ", among: []) == .builtIn(.easter))
        #expect(OccasionChoice.existing(named: "schulanfang", among: [schoolStart]) == .custom(schoolStart))
        #expect(OccasionChoice.existing(named: "Diwali", among: [schoolStart]) == nil)
    }

    @Test func draftKeepsCustomOccasion() throws {
        let context = try makeContext()
        let schoolStart = CustomOccasion(name: "Schulanfang")
        let gift = Gift(title: "Schultüte")
        context.insert(schoolStart)
        context.insert(gift)
        gift.occasionChoice = .custom(schoolStart)

        let draft = GiftDraft(gift: gift)
        #expect(draft.occasion == .custom(schoolStart))

        let copy = Gift(title: "")
        context.insert(copy)
        draft.apply(to: copy)
        #expect(copy.customOccasion === schoolStart)
    }
}

@MainActor
struct OccasionFindOrAddTests {
    @Test func addsANewCustomOccasion() throws {
        let context = try makeContext()
        let choice = OccasionChoice.findOrAdd(named: "  Diwali ", among: [], in: context)
        let stored = try context.fetch(FetchDescriptor<CustomOccasion>())
        #expect(stored.map(\.name) == ["Diwali"])
        #expect(choice == .custom(stored[0]))
    }

    @Test func returnsExistingOccasionsWithoutAdding() throws {
        let context = try makeContext()
        let diwali = CustomOccasion(name: "Diwali")
        context.insert(diwali)
        let easter = String(localized: Occasion.easter.title)

        #expect(OccasionChoice.findOrAdd(named: "diwali", among: [diwali], in: context) == .custom(diwali))
        #expect(OccasionChoice.findOrAdd(named: easter, among: [diwali], in: context) == .builtIn(.easter))
        #expect(OccasionChoice.findOrAdd(named: "   ", among: [diwali], in: context) == nil)
        #expect(try context.fetchCount(FetchDescriptor<CustomOccasion>()) == 1)
    }
}
