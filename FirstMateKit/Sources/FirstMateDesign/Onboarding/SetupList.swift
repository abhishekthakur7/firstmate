import SwiftUI

public struct SetupList: View {
    public struct Row: Identifiable {
        let title: String
        let symbol: String
        let subject: Subject
        let note: String
        let control: AnyView

        public var id: String { title }

        public init(
            title: String,
            symbol: String,
            subject: Subject,
            note: String,
            @ViewBuilder control: () -> some View
        ) {
            self.title = title
            self.symbol = symbol
            self.subject = subject
            self.note = note
            self.control = AnyView(control())
        }
    }

    @Environment(\.theme) private var theme
    let rows: [Row]

    public init(_ rows: [Row]) {
        self.rows = rows
    }

    public var body: some View {
        AnyView(theme.setupList(self))
    }
}
