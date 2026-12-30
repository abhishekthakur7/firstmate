import SwiftUI

struct ColumnHeaderButton: View {
    @Environment(\.theme) private var theme
    @State private var isHovered = false
    let header: ColumnHeader
    let alignment: Alignment

    var body: some View {
        Button(action: header.sort) {
            HStack(spacing: 3) {
                TermText(header.title, isMarked: false)
                if let order = header.order {
                    Image(systemName: order == .forward ? theme.table.ascendingSymbol : theme.table.descendingSymbol)
                        .imageScale(.small)
                }
            }
            // The longest titles need a little of the gap between columns to fit the arrow.
            .fixedSize()
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel(header.title)
        .accessibilityValue(header.order.map { $0 == .forward ? "Sorted ascending" : "Sorted descending" } ?? "")
        .accessibilityHint(header.order == nil ? "Sorts the table by this column" : "Reverses the order")
    }

    private var ink: Color {
        if header.order != nil { return theme.palette.ink }
        return isHovered ? theme.palette.secondaryInk : theme.palette.tertiaryInk
    }
}
