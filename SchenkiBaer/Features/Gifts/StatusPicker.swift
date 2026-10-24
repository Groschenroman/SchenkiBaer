import SwiftUI

/// Picks a gift's status, showing the chosen one's icon and name next to `label`.
///
/// A menu with its own label rather than a plain picker: the picker's value puts the status icon right against
/// its name.
struct StatusPicker<Label: View>: View {
    @Binding var selection: GiftStatus
    @ViewBuilder var label: Label

    var body: some View {
        Menu {
            Picker("Status", selection: $selection) {
                ForEach(GiftStatus.allCases) { status in
                    status.label.tag(status)
                }
            }
            .pickerStyle(.inline)
        } label: {
            LabeledContent {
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
            } label: {
                label
            }
        }
        .tint(.primary)
        .accessibilityLabel(Text("Status"))
        .accessibilityValue(Text(selection.title))
    }
}

extension StatusPicker where Label == Text {
    init(selection: Binding<GiftStatus>) {
        self.init(selection: selection) { Text("Status") }
    }
}
