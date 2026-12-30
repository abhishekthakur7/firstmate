import SwiftUI

extension NativeTheme {
    func alertPicture(mascot: MascotState, app: Image?) -> Image? {
        app ?? mascot.picture
    }

    func alertRules(_ content: AlertRuleList) -> some View {
        titledRows("Alerts", footnote: content.note) {
            if let notice = content.notice {
                HStack(spacing: 12) {
                    Text(notice.text).fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button(notice.actionTitle, action: notice.action).buttonStyle(PillButtonStyle())
                }
                .frame(minHeight: 46)
            }
            ForEach(content.rules) { rule in
                HStack(spacing: 12) {
                    NativeSymbolTile(
                        symbol: rule.symbol, color: palette.hue(of: rule.subject), size: 26, symbolSize: 13, radius: 7
                    )
                    VStack(alignment: .leading, spacing: 1) {
                        Text(rule.title)
                        Text(rule.note).font(typography.caption).foregroundStyle(palette.secondaryInk)
                    }
                    Spacer()
                    ValueMenu(value: rule.limit, secondValue: rule.window) { choiceMenuLabel(rule.limit.title) }
                        .opacity(rule.isOn.wrappedValue ? 1 : 0.45)
                    Toggle(rule.title, isOn: rule.isOn)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .labelsHidden()
                }
                .frame(minHeight: 46)
                .overlay(alignment: .top) {
                    if content.notice != nil || rule.id != content.rules.first?.id {
                        palette.line.frame(height: 1)
                    }
                }
            }
        }
        .font(typography.body)
    }

    func alertList(_ content: AlertList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.entries) { entry in
                HStack(spacing: 9) {
                    if let open = entry.open {
                        Button(action: open) { alertRow(entry) }.buttonStyle(.plain)
                    } else {
                        alertRow(entry)
                    }
                    if let action = entry.action {
                        Button(action.title, action: action.perform).buttonStyle(PillButtonStyle())
                    }
                }
                .overlay(alignment: .top) { separator(above: entry, in: content.entries) }
            }
        }
    }

    private func alertRow(_ entry: AlertList.Entry) -> some View {
        HStack(spacing: 9) {
            Group {
                if let icon = entry.icon {
                    icon.resizable()
                } else {
                    Image(systemName: entry.symbol).foregroundStyle(palette.hue(of: entry.subject))
                }
            }
            .frame(width: table.iconSize, height: table.iconSize)
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.text).font(typography.label)
                Text(entry.time).font(typography.caption).foregroundStyle(palette.secondaryInk)
            }
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .frame(height: 40)
        .contentShape(.rect)
    }
}
