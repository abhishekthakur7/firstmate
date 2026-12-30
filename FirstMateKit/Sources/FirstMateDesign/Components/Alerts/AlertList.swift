import SwiftUI

public struct AlertList: View {
    public struct Entry: Identifiable {
        public let id: AnyHashable
        /// Nil when no single app is responsible.
        let icon: Image?
        let symbol: String
        let subject: Subject
        let text: String
        let time: String
        let action: TitledAction?
        /// Nil when the row leads nowhere.
        let open: (() -> Void)?

        public init(
            id: some Hashable,
            icon: Image?,
            symbol: String,
            subject: Subject,
            text: String,
            time: String,
            action: TitledAction? = nil,
            open: (() -> Void)? = nil
        ) {
            self.id = AnyHashable(id)
            self.icon = icon
            self.symbol = symbol
            self.subject = subject
            self.text = text
            self.time = time
            self.action = action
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
