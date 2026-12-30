import SwiftUI

extension NativeTheme {
    func tableSection(_ content: TableSectionContent) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(content.title).font(typography.sectionTitle)
                Text(content.detail).font(typography.label).foregroundStyle(palette.secondaryInk)
                    .lineLimit(1)
                Spacer()
                let filter = content.filter
                Button { filter.isOn.wrappedValue.toggle() } label: {
                    Label(filter.title, systemImage: filter.isOn.wrappedValue ? "checkmark.square.fill" : "square")
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .help(filter.hint)
                .accessibilityAddTraits(filter.isOn.wrappedValue ? [.isToggle, .isSelected] : .isToggle)
                ForEach(content.commands) { command in
                    Button(command.title, action: command.perform).disabled(!command.isEnabled)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
            }
            content.rows
        }
        .padding(.top, 4)
    }

    func processList(_ content: ProcessListContent) -> some View {
        ForEach(content.processes) { process in
            InteractiveRow(
                id: process.isSelectable ? process.id : nil,
                label: process.name,
                value: process.spokenValue(columns: content.columns, decimals: metrics.figureDecimals),
                selection: content.selection,
                hoverFill: palette.well,
                press: process.showMore
            ) { status in
                processRow(process, columns: content.columns, status: status)
            }
        }
    }

    private func processRow(
        _ process: UsageTable.ProcessRow,
        columns: [UsageTable.Column],
        status: TableRowStatus
    ) -> some View {
        let ink = status.isSelected ? palette.selectedRowInk : palette.ink
        let secondaryInk = status.isSelected ? palette.selectedRowInk : palette.secondaryInk
        let tertiaryInk = status.isSelected ? palette.selectedRowInk : palette.tertiaryInk
        return UsageTableLayout(columns: columns) {
            HStack(spacing: 7) {
                if process.showMore != nil {
                    Image(systemName: "chevron.down").font(typography.caption).foregroundStyle(ink)
                }
                SearchedText(process.name, isMarked: !status.isSelected).foregroundStyle(ink)
                if let number = process.number {
                    SearchedText(number, isMarked: !status.isSelected).font(typography.caption).foregroundStyle(tertiaryInk)
                }
                if let note = process.note {
                    Text(note).font(typography.caption).foregroundStyle(secondaryInk)
                }
                if let badge = process.badge { StatusBadge(text: badge, isSelected: status.isSelected) }
                if let command = status.quickCommand {
                    Spacer(minLength: 0)
                    QuickCommandButton(command: command, size: 17, ink: secondaryInk, fill: palette.track)
                }
            }
            .padding(.leading, 45)
        } figure: { index in
            Text(process.figures[index]).foregroundStyle(index == 0 ? ink : secondaryInk)
        } share: {
            ShareCell(
                share: process.share,
                barFraction: process.share,
                color: tertiaryInk,
                isSelected: status.isSelected
            )
        } count: {
            // An empty view would drop out of the row and shift the columns before it.
            Text(verbatim: "")
        }
        .frame(height: 30)
        .overlay(alignment: .bottom) {
            if !status.isSelected { palette.line.frame(height: 1).padding(.leading, 36) }
        }
    }
}
