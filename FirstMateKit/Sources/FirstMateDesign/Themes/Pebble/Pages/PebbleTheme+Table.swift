import SwiftUI

extension PebbleTheme {
    func tableSection(_ content: TableSectionContent) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(content.title).font(typography.sectionTitle)
                Text(content.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
                    .lineLimit(1)
                Spacer()
                let filter = content.filter
                Button { filter.isOn.wrappedValue.toggle() } label: {
                    Label(filter.title, systemImage: filter.isOn.wrappedValue ? "checkmark" : "circle")
                }
                .buttonStyle(PebbleButtonStyle(theme: self, kind: .quiet, height: 28))
                .help(filter.hint)
                .accessibilityAddTraits(filter.isOn.wrappedValue ? [.isToggle, .isSelected] : .isToggle)
                ForEach(content.commands) { command in
                    Button(command.title, systemImage: command.symbol, action: command.perform)
                        .buttonStyle(PebbleButtonStyle(
                            theme: self,
                            kind: command.isEnabled ? .plain : .quiet,
                            ink: command.isDestructive && command.isEnabled ? palette.problem : nil,
                            height: 28
                        ))
                        .disabled(!command.isEnabled)
                }
            }
            .padding(.horizontal, 10)
            content.rows
            if let hint = content.hint {
                Text(hint)
                    .font(typography.caption)
                    .foregroundStyle(palette.secondaryInk)
                    .padding(EdgeInsets(top: 0, leading: 14, bottom: 6, trailing: 14))
            }
        }
        .padding(EdgeInsets(top: 18, leading: 8, bottom: 8, trailing: 8))
        .background { PebbleCardSurface(theme: self) }
    }

    /// Each row brings its own slice of the well. In a stack of their own, the rows would not exist until the
    /// stack is on screen, and the page could not scroll to them.
    @ViewBuilder
    func processList(_ content: ProcessListContent) -> some View {
        let shown = content.columns.indices.filter { content.columns[$0].isInEveryProcessList }
        PebbleProcessRow(
            name: Text("Process"),
            number: "PID",
            note: "What it does",
            figures: shown.map { (content.columns[$0].header.title, content.columns[$0].width) }
        )
        .font(table.headerFont)
        .foregroundStyle(palette.tertiaryInk)
        .frame(height: 28)
        .inWell(palette.well, isFirst: true, isLast: content.processes.isEmpty)
        ForEach(content.processes) { process in
            InteractiveRow(
                id: process.isSelectable ? process.id : nil,
                label: process.name,
                value: process.spokenValue(columns: content.columns, decimals: metrics.figureDecimals),
                selection: content.selection,
                hoverFill: palette.track,
                press: process.showMore
            ) { status in
                PebbleProcessRow(
                    name: processName(process, isSelected: status.isSelected),
                    number: process.number,
                    note: process.note,
                    figures: shown.map { (process.figures[$0], content.columns[$0].width) },
                    isSelected: status.isSelected,
                    quickCommand: status.quickCommand
                )
                .font(typography.label)
                .foregroundStyle(status.isSelected ? palette.selectedRowInk : palette.secondaryInk)
                .frame(height: 36)
            }
            .inWell(palette.well, isFirst: false, isLast: process.id == content.processes.last?.id)
        }
    }

    private func processName(_ process: UsageTable.ProcessRow, isSelected: Bool) -> some View {
        HStack(spacing: 8) {
            if process.showMore != nil { Image(systemName: "chevron.down") }
            SearchedText(process.name, isMarked: !isSelected)
            if let badge = process.badge { StatusBadge(text: badge, isSelected: isSelected) }
        }
        .foregroundStyle(isSelected ? palette.selectedRowInk : palette.ink)
    }
}

private extension View {
    func inWell(_ fill: Color, isFirst: Bool, isLast: Bool) -> some View {
        let top: CGFloat = isFirst ? 16 : 0
        let bottom: CGFloat = isLast ? 16 : 0
        return padding(EdgeInsets(top: isFirst ? 4 : 0, leading: 0, bottom: isLast ? 4 : 0, trailing: 0))
            .background(fill, in: .rect(
                topLeadingRadius: top, bottomLeadingRadius: bottom, bottomTrailingRadius: bottom, topTrailingRadius: top
            ))
            .padding(EdgeInsets(top: 0, leading: 4, bottom: isLast ? 6 : 0, trailing: 4))
    }
}
