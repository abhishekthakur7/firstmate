import SwiftUI

struct ValueMenu<Label: View>: View {
    let value: EditableValue
    @ViewBuilder let label: Label

    var body: some View {
        Menu {
            ForEach(value.options) { option in
                Toggle(option.title, isOn: Binding { option.isSelected } set: { _ in option.choose() })
            }
        } label: {
            label
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityLabel(value.name)
        .accessibilityValue(value.title)
    }
}
