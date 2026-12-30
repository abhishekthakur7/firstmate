import SwiftUI

struct ValueMenu<Label: View>: View {
    let value: EditableValue
    /// Changed from the same menu, for themes whose label speaks for both.
    var secondValue: EditableValue?
    @ViewBuilder let label: Label

    var body: some View {
        Menu {
            if let secondValue {
                Section(value.name) { options(of: value) }
                Section(secondValue.name) { options(of: secondValue) }
            } else {
                options(of: value)
            }
        } label: {
            label
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityLabel([value.name, secondValue?.name].compactMap(\.self).formatted(.list(type: .and)))
        .accessibilityValue(value.title)
    }

    private func options(of value: EditableValue) -> some View {
        ForEach(value.options) { option in
            Toggle(option.title, isOn: Binding { option.isSelected } set: { _ in option.choose() })
        }
    }
}
