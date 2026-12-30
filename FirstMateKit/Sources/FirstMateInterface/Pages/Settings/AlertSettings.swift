import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct AlertSettings: View {
    @Environment(\.theme) private var theme
    @Environment(AlertCenter.self) private var alerts
    @Environment(PermissionCenter.self) private var permissions

    var body: some View {
        AlertRuleList(note: wording.settingsNote, notice: notice, rules: alerts.rules.map(content))
    }

    private var wording: AlertWording { AlertWording(voice: theme.voice) }

    private var notice: AlertRuleList.Notice? {
        switch permissions.state(of: .notifications) {
        case .granted:
            nil
        case .notAsked:
            .init(text: "macOS has not been asked to show First Mate's notifications yet.", actionTitle: "Allow…") {
                permissions.ask(for: .notifications)
            }
        case .refused:
            .init(
                text: "Notifications are off for First Mate. Alerts are still listed in the app.",
                actionTitle: "Open System Settings"
            ) { permissions.openSettings(for: .notifications) }
        }
    }

    private func content(of rule: AlertRule) -> AlertRuleList.Rule {
        let words = wording.sentence(for: rule.kind)
        var sentence: [AlertRuleList.Rule.Fragment] = [
            .words(words.opening),
            .value(limit(of: rule) { wording.limit($0.limit, for: $0.kind) }),
        ]
        let window = words.middle == nil ? nil : window(of: rule)
        if let middle = words.middle, let window { sentence += [.words(middle), .value(window)] }
        return AlertRuleList.Rule(
            title: wording.ruleTitle(rule.kind),
            symbol: rule.kind.look.symbol,
            subject: rule.kind.look.subject,
            note: wording.ruleNote(rule),
            sentence: sentence,
            limit: limit(of: rule, title: wording.limitLabel),
            window: window,
            isOn: Binding { rule.isOn } set: { isOn in
                var changed = rule
                changed.isOn = isOn
                alerts.change(changed)
            }
        )
    }

    private func limit(of rule: AlertRule, title: (AlertRule) -> String) -> EditableValue {
        value("Limit", of: rule, changing: \.limit, to: rule.kind.limitChoices, title: title)
    }

    private func window(of rule: AlertRule) -> EditableValue {
        value("Period", of: rule, changing: \.window, to: rule.kind.windowChoices) {
            wording.window($0.window, for: $0.kind)
        }
    }

    private func value(
        _ name: String,
        of rule: AlertRule,
        changing part: WritableKeyPath<AlertRule, Double>,
        to choices: [Double],
        title: (AlertRule) -> String
    ) -> EditableValue {
        EditableValue(name: name, title: title(rule), options: choices.map { choice in
            var changed = rule
            changed[keyPath: part] = choice
            return .init(title: title(changed), isSelected: choice == rule[keyPath: part]) { alerts.change(changed) }
        })
    }
}

extension AlertKind {
    fileprivate var limitChoices: [Double] {
        switch self {
        case .busyProcessor: [50, 90, 200, 400]
        case .growingMemory: [0.5, 1, 2, 4].map { $0 * 1_073_741_824 }
        case .memoryPressure: [MemoryPressure.high, .critical].map { Double($0.rawValue) }
        case .heavyWriting: [5e9, 10e9, 20e9, 50e9, 100e9]
        case .heavyTraffic: [1e9, 5e9, 10e9, 50e9]
        }
    }

    fileprivate var windowChoices: [TimeInterval] {
        self == .busyProcessor ? [300, 600, 1800] : [1800, 3600, 7200]
    }
}
