import SwiftUI

struct RevealButton: View {
    @Environment(\.theme) private var theme
    let reveal: () -> Void

    var body: some View {
        Button(action: reveal) {
            Image(systemName: "arrow.up.forward.square")
                .foregroundStyle(theme.palette.tertiaryInk)
                .frame(minWidth: 24, minHeight: 24)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // Easier to hit than the glyph alone, without pushing the row around it apart.
        .padding(-4)
        .help("Show in Finder")
        .accessibilityLabel("Show in Finder")
    }
}
