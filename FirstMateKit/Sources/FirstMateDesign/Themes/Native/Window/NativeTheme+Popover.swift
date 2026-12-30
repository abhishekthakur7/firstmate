import SwiftUI

extension NativeTheme {
    func popover(_ content: PopoverContent) -> some View {
        VStack(spacing: 8) {
            PopoverTabStrip(
                tabs: content.tabs, selection: content.selection, height: 28,
                selectedFill: .veil(light: 1, dark: 0.18), tintsSelectionBySubject: true
            )
            content.page
            HStack(spacing: 8) {
                Button("Open First Mate", action: content.openWindow)
                Spacer()
                Button(action: content.openSettings) { Image(systemName: "gearshape") }
                    .accessibilityLabel("Settings")
                    .help("Settings")
                Button("Quit", action: content.quit).accessibilityLabel("Quit First Mate")
            }
            .buttonStyle(PillButtonStyle())
            .padding(EdgeInsets(top: 2, leading: 4, bottom: 2, trailing: 4))
        }
        .padding(10)
        .frame(width: 344)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
    }

    func popoverCard(_ content: PopoverCardContent) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title = content.title {
                Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(palette.secondaryInk)
            }
            content.content
        }
        .padding(EdgeInsets(top: content.title == nil ? 2 : 8, leading: 12, bottom: 2, trailing: 12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Self.popoverCardFill, in: .rect(cornerRadius: 12))
    }

    func glanceRow(_ content: GlanceRow) -> some View {
        HStack(spacing: 8) {
            Image(systemName: content.symbol)
                .font(.system(size: 14))
                .foregroundStyle(palette.hue(of: content.subject))
                .frame(width: 20)
            Text(content.name).frame(minWidth: 58, alignment: .leading).fixedSize()
            HStack(spacing: 4) {
                if content.isProblem { Image(systemName: "exclamationmark.triangle.fill").imageScale(.small) }
                Text("""
                \(Text(content.value).fontWeight(.semibold)) \
                \(Text(content.remark).font(typography.caption).foregroundStyle(palette.secondaryInk))
                """)
                .minimumScaleFactor(0.8)
            }
            .foregroundStyle(content.isProblem ? palette.problem : palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                content.trend.withoutEndMark
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(palette.tertiaryInk)
            }
        }
        .lineLimit(1)
        .frame(height: 34)
        .overlay(alignment: .top) { if !content.isFirst { palette.line.frame(height: 1) } }
    }

    func glanceSummary(_ content: GlanceSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(content.value).font(typography.figure)
                Spacer(minLength: 8)
                Text(content.context)
                    .font(typography.label)
                    .foregroundStyle(content.isProblem ? palette.problem : palette.secondaryInk)
                    .minimumScaleFactor(0.85)
            }
            .lineLimit(1)
            content.chart
            palette.line.frame(height: 1)
            HStack(alignment: .top, spacing: 8) {
                ForEach(content.stats) { stat in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(stat.label).font(typography.caption).foregroundStyle(palette.secondaryInk)
                        Text(stat.value).font(.system(size: 12, weight: .semibold))
                    }
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            if let note = content.statsNote {
                Text(note).font(typography.caption).foregroundStyle(palette.tertiaryInk)
            }
        }
        .padding(.vertical, 8)
    }

    func leadingApp(_ content: LeadingAppContent) -> some View {
        let ink = content.status.isSelected ? palette.selectedRowInk : palette.ink
        return HStack(spacing: 8) {
            content.app.icon.resizable().frame(width: 20, height: 20)
            Text(content.app.name)
            if let badge = content.app.badge { StatusBadge(text: badge, isSelected: content.status.isSelected) }
            Spacer(minLength: 4)
            if let command = content.status.quickCommand {
                QuickCommandButton(command: command, size: 17, ink: ink, fill: palette.track)
            }
            Text(content.app.value).layoutPriority(1)
        }
        .foregroundStyle(ink)
        .lineLimit(1)
        .padding(.horizontal, 6)
        .frame(height: 34)
        .overlay(alignment: .top) {
            if !content.isFirst, !content.status.isSelected { palette.line.frame(height: 1).padding(.horizontal, 6) }
        }
    }
}
