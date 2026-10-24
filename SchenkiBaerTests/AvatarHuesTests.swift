import Foundation
import SwiftData
import Testing
@testable import SchenkiBaer

@MainActor
struct AvatarHuesTests {
    @Test func aFreshHueKeepsAwayFromTheOthers() {
        // Hues at the top and bottom of the wheel are close to each other.
        let taken = [0.0, 0.3, 0.6, 0.95]
        for _ in 0..<20 {
            let hue = AvatarHues.fresh(avoiding: taken)
            #expect((0..<1).contains(hue))
            #expect(taken.allSatisfy { min(abs(hue - $0), 1 - abs(hue - $0)) > 0.04 })
        }
    }

    @Test func peopleWithoutAColorGetOneThatStays() throws {
        let context = try makeContext()
        let anna = Person(name: "Anna")
        let ben = Person(name: "Ben")
        // Without a color, like people added before avatars had colors.
        [anna, ben].forEach(context.insert)

        AvatarHues.assignMissing(in: context)
        let hues = [anna.avatarHue, ben.avatarHue]
        #expect(hues.allSatisfy { $0 != nil })
        #expect(anna.avatarHue != ben.avatarHue)

        AvatarHues.assignMissing(in: context)
        #expect([anna.avatarHue, ben.avatarHue] == hues)
    }
}
