import SwiftUI

struct RankingRow<Content: View>: View {
    @Environment(\.theme) private var theme
    @State private var isHovered = false
    let entry: Ranking.Entry
    @ViewBuilder let content: Content

    var body: some View {
        Button(action: entry.choose) {
            content
                .background {
                    // Reaches outside the row, which keeps its place among rows that are not chosen.
                    RoundedRectangle(cornerRadius: theme.table.rowRadius)
                        .fill(fill)
                        .padding(.horizontal, -6)
                        .padding(.vertical, -3)
                }
                .contentShape(Rectangle().inset(by: -3))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityAddTraits(entry.isChosen ? .isSelected : [])
    }

    private var fill: Color {
        if entry.isChosen { return theme.palette.selection }
        // Not `well`, as in other lists: a theme may put the whole ranking on that colour.
        return isHovered ? theme.palette.line : .clear
    }
}
