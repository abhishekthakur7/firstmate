import SwiftUI

public struct AccessoryList: View {
    public struct Entry: Identifiable {
        public let id: Int
        let name: String
        let symbol: String
        let percent: Double
        let isLow: Bool

        public init(id: Int, name: String, symbol: String, percent: Double, isLow: Bool) {
            self.id = id
            self.name = name
            self.symbol = symbol
            self.percent = percent
            self.isLow = isLow
        }

        var percentText: String { percent.formatted(.number.precision(.fractionLength(0))) + "%" }
    }

    @Environment(\.theme) private var theme
    let entries: [Entry]

    public init(_ entries: [Entry]) {
        self.entries = entries
    }

    public var body: some View {
        AnyView(theme.accessories(self))
    }
}

extension View {
    /// Makes one accessory a single thing to point at and to hear, whose name can be read in full.
    func represents(_ entry: AccessoryList.Entry) -> some View {
        contentShape(.rect)
            .help(entry.name)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(entry.name)
            .accessibilityValue(entry.percentText + (entry.isLow ? ", low" : ""))
    }
}
