import SwiftUI

public struct SettingsSection: View {
    /// How much room a line's control needs. The theme decides whether that fits beside the title.
    public enum ControlKind {
        case small, flags, pictures
    }

    public struct Line: Identifiable {
        let title: String
        let note: String
        let kind: ControlKind
        let control: AnyView

        public var id: String { title }

        /// - Parameter obstacle: Why the control would do nothing at the moment. It takes the place of the note.
        public init(
            _ title: String,
            note: String,
            obstacle: String? = nil,
            kind: ControlKind = .small,
            @ViewBuilder control: () -> some View
        ) {
            self.title = title
            self.note = obstacle ?? note
            self.kind = kind
            self.control = AnyView(control().disabled(obstacle != nil).opacity(obstacle == nil ? 1 : 0.5))
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let symbol: String
    let subject: Subject
    let lines: [Line]

    public init(_ title: String, symbol: String, subject: Subject, lines: [Line]) {
        self.title = title
        self.symbol = symbol
        self.subject = subject
        self.lines = lines
    }

    public var body: some View {
        AnyView(theme.settingsSection(self))
    }
}
