import SwiftUI

extension PebbleTheme {
    func popover(_ content: PopoverContent) -> some View {
        VStack(spacing: 9) {
            PopoverTabStrip(
                tabs: content.tabs, selection: content.selection, height: 32,
                selectedFill: controls.selectedFill, tintsSelectionBySubject: false
            )
            content.page
            HStack(spacing: 8) {
                Button(action: content.openWindow) { Text("Open First Mate").frame(maxWidth: .infinity) }
                    .buttonStyle(PebbleButtonStyle(theme: self, kind: .prominent, height: 30))
                Button(action: content.openSettings) { Image(systemName: "gearshape") }
                    .buttonStyle(PebbleButtonStyle(theme: self, kind: .plain, height: 30))
                    .accessibilityLabel("Settings")
                    .help("Settings")
                Button("Quit", action: content.quit)
                    .buttonStyle(PebbleButtonStyle(theme: self, kind: .plain, height: 30))
                    .accessibilityLabel("Quit First Mate")
                    .fixedSize()
            }
            .padding(.horizontal, 2)
        }
        .padding(9)
        .frame(width: 324)
        .background {
            RoundedRectangle(cornerRadius: 24).fill(palette.page).shadow(color: .black.opacity(0.28), radius: 11, y: 5)
        }
        .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(palette.line) }
    }

    func popoverCard(_ content: PopoverCardContent) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if let title = content.title { Text(title).font(typography.labelValue) }
            content.content
        }
        .padding(EdgeInsets(top: content.title == nil ? 5 : 9, leading: 14, bottom: 6, trailing: 14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.card, in: .rect(cornerRadius: 18))
    }

    func glanceRow(_ content: GlanceRow) -> some View {
        HStack(spacing: 10) {
            PebbleBadge(symbol: content.symbol, color: palette.hue(of: content.subject), size: 26)
            Text(content.name).font(.system(size: 13.5, weight: .semibold)).fixedSize()
            HStack(spacing: 4) {
                if content.isProblem { Image(systemName: "exclamationmark.triangle.fill").imageScale(.small) }
                Text(content.figure).minimumScaleFactor(0.8)
            }
            .font(.system(size: 12.5, weight: content.isProblem ? .semibold : .regular))
            .foregroundStyle(content.isProblem ? palette.problem : palette.secondaryInk)
            .frame(maxWidth: .infinity, alignment: .trailing)
            HStack(spacing: 6) {
                content.trend
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(palette.tertiaryInk)
            }
        }
        .lineLimit(1)
        .frame(height: 38)
    }

    func glanceSummary(_ content: GlanceSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(content.value).font(.system(size: 32, weight: .semibold, design: .rounded)).lineLimit(1)
                Text(content.remark)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(content.isProblem ? palette.problem : palette.ink)
                Text(content.context).font(typography.caption).foregroundStyle(palette.tertiaryInk)
            }
            .minimumScaleFactor(0.8)
            content.chart
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 2), spacing: 8) {
                ForEach(content.stats) { LabeledFigure($0.label, value: $0.value) }
            }
            if let note = content.statsNote {
                Text(note).font(typography.caption).foregroundStyle(palette.tertiaryInk)
            }
        }
        .padding(EdgeInsets(top: 6, leading: 0, bottom: 4, trailing: 0))
    }

    func leadingApp(_ content: LeadingAppContent) -> some View {
        let isSelected = content.status.isSelected
        return HStack(spacing: 8) {
            content.app.icon.resizable().frame(width: 21, height: 21)
            Text(content.app.name)
            if let badge = content.app.badge { StatusBadge(text: badge, isSelected: isSelected) }
            Spacer(minLength: 4)
            if let command = content.status.quickCommand {
                QuickCommandButton(command: command, size: 20, ink: palette.problem, fill: palette.card)
            } else {
                Text(content.app.count)
                    .font(typography.caption)
                    .foregroundStyle(isSelected ? palette.selectedRowInk : palette.tertiaryInk)
            }
            Text(content.app.value).fontWeight(.semibold).frame(minWidth: 66, alignment: .trailing).layoutPriority(1)
        }
        .font(typography.label)
        .foregroundStyle(isSelected ? palette.selectedRowInk : palette.ink)
        .lineLimit(1)
        .padding(.horizontal, 6)
        .frame(height: 30)
    }
}
