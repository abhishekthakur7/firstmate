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

        public init(
            _ title: String,
            note: String,
            kind: ControlKind = .small,
            @ViewBuilder control: () -> some View
        ) {
            self.title = title
            self.note = note
            self.kind = kind
            self.control = AnyView(control())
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
