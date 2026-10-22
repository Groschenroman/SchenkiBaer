import SwiftData
import SwiftUI

struct PersonRow: View {
    let person: Person

    var body: some View {
        HStack(spacing: 12) {
            PersonAvatar(person: person)

            VStack(alignment: .leading, spacing: 2) {
                Text(person.name)
                    .font(.headline)
                if let birthday = person.birthdayText, let next = person.nextBirthdayText() {
                    Text("\(Image(systemName: "birthday.cake")) \(birthday) · \(next)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .accessibilityLabel(Text("Geburtstag: \(birthday), \(next)"))
                }
            }

            if person.hasBirthdaySoon() {
                Spacer(minLength: 0)
                BirthdayBear()
                    .frame(height: 48)
            }
        }
    }
}

#Preview {
    List {
        ForEach(PreviewData.people) { PersonRow(person: $0) }
    }
    .modelContainer(PreviewData.container)
}
