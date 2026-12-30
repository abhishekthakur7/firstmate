import SwiftUI

public struct Ranking: View {
    public struct Entry: Identifiable {
        public let id: AnyHashable
        let icon: Image
        let name: String
        let value: String
        /// Relative to the first entry, from 0 to 1.
        let fraction: Double
        let isChosen: Bool
        let choose: () -> Void

        public init(
            id: AnyHashable,
            icon: Image,
            name: String,
            value: String,
            fraction: Double,
            isChosen: Bool,
            choose: @escaping () -> Void
        ) {
            self.id = id
            self.icon = icon
            self.name = name
            self.value = value
            self.fraction = fraction
            self.isChosen = isChosen
            self.choose = choose
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let subtitle: String
    let entries: [Entry]
    let color: Color
    let emptyText: String

    public init(title: String, subtitle: String, entries: [Entry], color: Color, emptyText: String) {
        self.title = title
        self.subtitle = subtitle
        self.entries = entries
        self.color = color
        self.emptyText = emptyText
    }

    public var body: some View {
        AnyView(theme.ranking(self))
    }
}
