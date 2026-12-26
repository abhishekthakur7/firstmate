import SwiftUI

public struct ChoiceTiles<Value: Hashable, Thumbnail: View>: View {
    @Environment(\.theme) private var theme
    @Binding private var selection: Value
    private let options: [(value: Value, title: String)]
    private let thumbnail: (Value) -> Thumbnail

    public init(
        selection: Binding<Value>,
        options: [(value: Value, title: String)],
        @ViewBuilder thumbnail: @escaping (Value) -> Thumbnail
    ) {
        _selection = selection
        self.options = options
        self.thumbnail = thumbnail
    }

    public var body: some View {
        HStack(spacing: 14) {
            ForEach(options, id: \.value) { option in
                Button {
                    selection = option.value
                } label: {
                    AnyView(theme.choiceTile(ChoiceTileContent(
                        title: option.title,
                        isSelected: selection == option.value,
                        thumbnail: AnyView(thumbnail(option.value))
                    )))
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option.value ? .isSelected : [])
            }
        }
    }
}
