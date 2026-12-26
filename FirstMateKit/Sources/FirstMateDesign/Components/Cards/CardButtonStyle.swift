import SwiftUI

struct CardButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay {
                RoundedRectangle(cornerRadius: theme.metrics.cardRadius)
                    .strokeBorder(theme.palette.line, lineWidth: 2)
                    .opacity(isHovered ? 1 : 0)
            }
            .opacity(configuration.isPressed ? 0.75 : 1)
            .onHover { isHovered = $0 }
    }
}
