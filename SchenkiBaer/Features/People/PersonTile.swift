import SwiftUI

/// A person in the people overview's grid: a large avatar, the name, and the birthday below, with the party
/// bear at the corner when it's coming up.
struct PersonTile: View {
    let person: Person

    var body: some View {
        VStack(spacing: 6) {
            PersonAvatar(person: person, size: 64)
                .padding(.top, 4)
            Text(person.name)
                .font(.headline)
                .lineLimit(2)
            if let birthday = person.birthdayText, let next = person.nextBirthdayText() {
                VStack(spacing: 1) {
                    Text("\(Image(systemName: "birthday.cake")) \(birthday)")
                    Text(next)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Geburtstag: \(birthday), \(next)"))
            }
            Spacer(minLength: 0)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color.cardBackground, in: .rect(cornerRadius: 18, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if person.hasBirthdaySoon() {
                BirthdayBear()
                    .frame(height: 40)
                    .padding(8)
            }
        }
    }
}
