import SwiftUI

/// Picks a gift's status, showing the chosen one's icon and name next to `label`.
///
/// A menu of its own rather than a plain picker: the picker's value puts the status icon right against its name.
struct StatusPicker<Label: View>: View {
    @Binding var selection: GiftStatus
    @ViewBuilder var label: Label

    var body: some View {
        LabeledContent {
            // Only the value opens the menu, as with a system picker: with the whole row as its label, the menu
            // would morph back into the row when closing, wobbling if the list scrolls meanwhile.
            Menu {
                Picker("Status", selection: $selection) {
                    ForEach(GiftStatus.allCases) { status in
                        status.label.tag(status)
                    }
                }
                .pickerStyle(.inline)
            } label: {
                HStack(spacing: 4) {
                    // Icon and name side by side rather than as a `Label`: a menu lays out its label's labels
                    // itself, ignoring their style, and puts the icon right against the name.
                    HStack(spacing: 10) {
                        Image(systemName: selection.systemImage)
                        Text(selection.title)
                    }
                    Image(systemName: "chevron.up.chevron.down")
                        .imageScale(.small)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(.secondary)
            }
            .tint(.primary)
            .accessibilityLabel(Text("Status"))
            .accessibilityValue(Text(selection.title))
        } label: {
            label
        }
    }
}

extension StatusPicker where Label == Text {
    init(selection: Binding<GiftStatus>) {
        self.init(selection: selection) { Text("Status") }
    }
}
