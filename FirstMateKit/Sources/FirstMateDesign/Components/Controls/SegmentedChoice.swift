import SwiftUI

public struct SegmentedChoice<Value: Hashable>: View {
    public struct Option {
        let value: Value
        let title: String
        /// Why the option is unavailable. Nil when it can be chosen.
        let obstacle: String?

        public init(_ value: Value, title: String, obstacle: String? = nil) {
            self.value = value
            self.title = title
            self.obstacle = obstacle
        }
    }

    @Environment(\.theme) private var theme
    @Binding private var selection: Value
    private let options: [Option]

    public init(selection: Binding<Value>, options: [Option]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value, content: segment)
        }
        .padding(theme.controls.segmentInset)
        .background(theme.controls.fill, in: .capsule)
        .fixedSize()
    }

    private func segment(_ option: Option) -> some View {
        let style = theme.controls
        let isSelected = option.value == selection
        return Button {
            selection = option.value
        } label: {
            Text(option.title)
                .font(isSelected ? style.selectedFont : style.font)
                .foregroundStyle(isSelected ? theme.palette.ink : theme.palette.secondaryInk)
                .padding(.horizontal, style.horizontalPadding)
                .frame(height: style.height)
                .background {
                    if isSelected {
                        Capsule().fill(style.selectedFill).shadow(color: .black.opacity(0.14), radius: 1.5, y: 1)
                    }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(option.obstacle != nil)
        .opacity(option.obstacle == nil ? 1 : 0.45)
        .help(option.obstacle ?? "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
