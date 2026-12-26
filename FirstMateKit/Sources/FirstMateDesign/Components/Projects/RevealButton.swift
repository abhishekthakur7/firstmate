import SwiftUI

struct RevealButton: View {
    @Environment(\.theme) private var theme
    let reveal: () -> Void

    var body: some View {
        Button(action: reveal) {
            Image(systemName: "arrow.up.forward.square")
                .foregroundStyle(theme.palette.tertiaryInk)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help("Show in Finder")
        .accessibilityLabel("Show in Finder")
    }
}
