import SwiftUI

public struct PillButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        let style = theme.controls
        let isDestructive = configuration.role == .destructive
        configuration.label
            .font(style.selectedFont)
            .foregroundStyle(isDestructive ? theme.palette.problem : theme.palette.ink)
            .padding(.horizontal, style.horizontalPadding)
            .frame(height: style.height)
            .background(isDestructive ? style.destructiveFill : style.fill, in: .capsule)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .fixedSize()
    }
}
