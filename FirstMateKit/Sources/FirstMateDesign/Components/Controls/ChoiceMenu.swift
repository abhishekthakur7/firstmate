import SwiftUI

/// For options whose titles are too long for a `SegmentedChoice`.
public struct ChoiceMenu<Value: Hashable>: View {
    @Environment(\.theme) private var theme
    @Binding private var selection: Value
    private let options: [(value: Value, title: String)]

    public init(selection: Binding<Value>, options: [(value: Value, title: String)]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        Menu {
            Picker("", selection: $selection) {
                ForEach(options, id: \.value) { Text($0.title).tag($0.value) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            AnyView(theme.choiceMenuLabel(options.first { $0.value == selection }?.title ?? ""))
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
    }
}
