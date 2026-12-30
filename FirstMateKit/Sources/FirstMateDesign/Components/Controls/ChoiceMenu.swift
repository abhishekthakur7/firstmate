import SwiftUI

/// For options whose titles are too long for a `SegmentedChoice`.
public struct ChoiceMenu<Value: Hashable>: View {
    @Environment(\.theme) private var theme
    private let name: String
    @Binding private var selection: Value
    private let options: [(value: Value, title: String)]

    /// - Parameter name: What the choice is about, for VoiceOver.
    public init(_ name: String, selection: Binding<Value>, options: [(value: Value, title: String)]) {
        self.name = name
        _selection = selection
        self.options = options
    }

    public var body: some View {
        let current = options.first { $0.value == selection }?.title ?? ""
        Menu {
            Picker(name, selection: $selection) {
                ForEach(options, id: \.value) { Text($0.title).tag($0.value) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            AnyView(theme.choiceMenuLabel(current))
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel(name)
        .accessibilityValue(current)
    }
}
