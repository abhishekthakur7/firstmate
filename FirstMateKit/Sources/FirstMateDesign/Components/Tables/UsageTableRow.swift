import SwiftUI

struct UsageTableRow: View {
    @Environment(\.theme) private var theme
    let row: UsageTable.Row
    let columns: [UsageTable.Column]
    let barFraction: Double
    let color: Color
    let isOpen: Bool
    let selection: TableSelection
    let toggle: () -> Void

    var body: some View {
        let figures = row.figures()
        let badge = row.badge()
        InteractiveRow(
            id: row.id,
            label: row.name,
            value: row.spokenValue(
                badge: badge,
                figures: figures,
                isOpen: isOpen,
                columns: columns,
                decimals: theme.metrics.figureDecimals
            ),
            selection: selection,
            hoverFill: theme.palette.well,
            disclosure: (isOpen ? "Hide Processes" : "Show Processes", toggle)
        ) { status in
            let ink = status.isSelected ? theme.palette.selectedRowInk : theme.palette.ink
            let quietInk = status.isSelected ? theme.palette.selectedRowInk : theme.palette.secondaryInk
            UsageTableLayout(columns: columns, quickCommand: status.quickCommand) {
                name(badge: badge, status: status)
            } figure: { index in
                Text(figures[index])
                    .font(index == 0 ? theme.table.nameFont : theme.table.figureFont)
                    .foregroundStyle(index == 0 ? ink : quietInk)
            } share: {
                ShareCell(
                    share: row.share,
                    barFraction: barFraction,
                    color: color,
                    isSelected: status.isSelected
                )
            } count: {
                Text(row.count).font(theme.table.figureFont).foregroundStyle(quietInk)
            }
            .foregroundStyle(ink)
            .frame(height: theme.table.rowHeight)
            .overlay(alignment: .bottom) {
                if theme.table.hasSeparators && !status.isSelected {
                    theme.palette.line.frame(height: 1).padding(.leading, theme.table.iconSize + 16)
                }
            }
        }
    }

    private func name(badge: String?, status: TableRowStatus) -> some View {
        let quietInk = status.isSelected ? theme.palette.selectedRowInk : theme.palette.tertiaryInk
        return HStack(spacing: 8) {
            Button(action: toggle) {
                Image(systemName: "chevron.right")
                    .font(.system(size: theme.table.chevronSize, weight: .semibold))
                    .foregroundStyle(quietInk)
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
                    .frame(width: theme.table.chevronSize, height: theme.table.rowHeight)
                    .contentShape(.rect.inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
            row.icon().resizable().frame(width: theme.table.iconSize, height: theme.table.iconSize)
            SearchedText(row.name, isMarked: !status.isSelected).font(theme.table.nameFont).lineLimit(1).layoutPriority(1)
            if let note = row.note {
                Text(note).font(theme.typography.caption).foregroundStyle(quietInk).lineLimit(1)
            }
            if let badge { StatusBadge(text: badge, isSelected: status.isSelected) }
            if theme.table.quickCommandWidth == nil, let command = status.quickCommand {
                Spacer(minLength: 0)
                QuickCommandButton(command: command, size: 17, ink: quietInk, fill: theme.palette.track)
            }
        }
    }
}
