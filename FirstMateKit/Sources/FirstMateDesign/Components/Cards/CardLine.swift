import SwiftUI

/// One line of a list in a card. A button when there is something to choose.
struct CardLine<Content: View>: View {
    /// How far the fill reaches beyond the line, into the card's padding.
    private static var reach: CGFloat { 10 }

    @Environment(\.theme) private var theme
    @State private var isHovered = false
    let isFirst: Bool
    let choose: (() -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        if let choose {
            Button(action: choose) {
                line
                    .padding(.horizontal, Self.reach)
                    .background(isHovered ? theme.palette.well : .clear, in: .rect(cornerRadius: theme.table.rowRadius))
                    .contentShape(.rect)
                    .padding(.horizontal, -Self.reach)
            }
            .buttonStyle(.plain)
            .onHover { isHovered = $0 }
        } else {
            line
        }
    }

    private var line: some View {
        HStack(spacing: 9) { content }
            .lineLimit(1)
            .frame(height: theme.table.rowHeight)
            .overlay(alignment: .top) {
                if theme.table.hasSeparators, !isFirst { theme.palette.line.frame(height: 1) }
            }
            .accessibilityElement(children: .combine)
    }
}
