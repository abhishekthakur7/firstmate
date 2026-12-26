import SwiftUI

public struct AlertList: View {
    public struct Entry: Identifiable {
        public let id: UUID
        /// Nil when no single app is responsible.
        let icon: Image?
        let symbol: String
        let subject: Subject
        let text: String
        let time: String
        let open: () -> Void

        public init(
            id: UUID,
            icon: Image?,
            symbol: String,
            subject: Subject,
            text: String,
            time: String,
            open: @escaping () -> Void
        ) {
            self.id = id
            self.icon = icon
            self.symbol = symbol
            self.subject = subject
            self.text = text
            self.time = time
            self.open = open
        }
    }

    @Environment(\.theme) private var theme
    let entries: [Entry]

    public init(_ entries: [Entry]) {
        self.entries = entries
    }

    public var body: some View {
        AnyView(theme.alertList(self))
    }
}
