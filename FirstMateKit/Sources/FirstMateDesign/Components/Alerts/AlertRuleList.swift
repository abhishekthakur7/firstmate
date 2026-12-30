import SwiftUI

public struct AlertRuleList: View {
    public struct Rule: Identifiable {
        public enum Fragment {
            case words(String)
            case value(EditableValue)
        }

        let title: String
        let symbol: String
        let subject: Subject
        let note: String
        /// The whole rule, with its editable values in place. Themes show either this or `note` with
        /// `limit` and `window`.
        let sentence: [Fragment]
        let limit: EditableValue
        /// Nil for a rule that does not look back over time.
        let window: EditableValue?
        let isOn: Binding<Bool>

        public var id: String { title }

        public init(
            title: String,
            symbol: String,
            subject: Subject,
            note: String,
            sentence: [Fragment],
            limit: EditableValue,
            window: EditableValue?,
            isOn: Binding<Bool>
        ) {
            self.title = title
            self.symbol = symbol
            self.subject = subject
            self.note = note
            self.sentence = sentence
            self.limit = limit
            self.window = window
            self.isOn = isOn
        }
    }

    /// A reason alerts do not reach the user, with the action that fixes it.
    public struct Notice {
        let text: String
        let actionTitle: String
        let action: () -> Void

        public init(text: String, actionTitle: String, action: @escaping () -> Void) {
            self.text = text
            self.actionTitle = actionTitle
            self.action = action
        }
    }

    @Environment(\.theme) private var theme
    let note: String
    let notice: Notice?
    let rules: [Rule]

    public init(note: String, notice: Notice?, rules: [Rule]) {
        self.note = note
        self.notice = notice
        self.rules = rules
    }

    public var body: some View {
        AnyView(theme.alertRules(self))
    }
}
