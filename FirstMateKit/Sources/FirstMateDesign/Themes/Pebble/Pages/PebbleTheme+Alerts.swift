import SwiftUI

extension PebbleTheme {
    func alertPicture(mascot: MascotState, app: Image?) -> Image? {
        mascot.picture
    }

    func alertRules(_ content: AlertRuleList) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsHeading("Alerts", symbol: "bell", subject: .sensors)
            Text(content.note).font(typography.caption).foregroundStyle(palette.secondaryInk)
            if let notice = content.notice {
                HStack(spacing: 12) {
                    Text(notice.text).font(typography.label).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(notice.actionTitle, action: notice.action).buttonStyle(PillButtonStyle())
                }
                .padding(12)
                .background(palette.problem.opacity(0.12), in: .rect(cornerRadius: 16))
            }
            ForEach(content.rules) { rule in
                HStack(alignment: .top, spacing: 12) {
                    PebbleBadge(symbol: rule.symbol, color: palette.hue(of: rule.subject), size: 32)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(rule.title).font(typography.emphasis)
                        sentence(of: rule)
                    }
                    Spacer(minLength: 0)
                    Toggle(rule.title, isOn: rule.isOn)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .tint(palette.action)
                }
            }
        }
        .padding(metrics.cardPadding)
        .frame(maxWidth: 460, alignment: .leading)
        .background { PebbleCardSurface(theme: self) }
    }

    private func sentence(of rule: AlertRuleList.Rule) -> some View {
        FlowLayout(spacing: 4, lineSpacing: 3) {
            ForEach(Array(rule.sentence.enumerated()), id: \.offset) { _, fragment in
                switch fragment {
                case .words(let words):
                    ForEach(Array(words.split(separator: " ").enumerated()), id: \.offset) { _, word in
                        Text(word)
                            .frame(height: valueHeight)
                            .foregroundStyle(rule.isOn.wrappedValue ? palette.secondaryInk : palette.tertiaryInk)
                    }
                    .accessibilityHidden(true)
                case .value(let value):
                    ValueMenu(value: value) { valueLabel(value.title, isOn: rule.isOn.wrappedValue) }
                }
            }
        }
        .font(typography.label)
    }

    private var valueHeight: CGFloat { 22 }

    private func valueLabel(_ title: String, isOn: Bool) -> some View {
        Text(title)
            .fontWeight(.semibold)
            .foregroundStyle(isOn ? palette.action : palette.tertiaryInk)
            .padding(.horizontal, 10)
            .frame(height: valueHeight)
            .background(isOn ? palette.action.opacity(0.14) : palette.well, in: .capsule)
            .contentShape(.capsule)
    }

    func alertList(_ content: AlertList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.entries) { entry in
                HStack(spacing: 10) {
                    if let open = entry.open {
                        Button(action: open) { alertRow(entry) }.buttonStyle(.plain)
                    } else {
                        alertRow(entry)
                    }
                    if let action = entry.action {
                        Button(action.title, action: action.perform).buttonStyle(PillButtonStyle())
                    }
                }
            }
        }
    }

    private func alertRow(_ entry: AlertList.Entry) -> some View {
        HStack(alignment: .top, spacing: 10) {
            PebbleBadge(symbol: entry.symbol, color: palette.hue(of: entry.subject), size: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.text).font(typography.label).fixedSize(horizontal: false, vertical: true)
                Text(entry.time).font(typography.caption).foregroundStyle(palette.tertiaryInk)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 5)
        .contentShape(.rect)
    }
}
