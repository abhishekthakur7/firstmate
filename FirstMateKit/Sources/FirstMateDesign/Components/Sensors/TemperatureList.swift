import SwiftUI

public struct TemperatureList: View {
    public struct Entry: Identifiable {
        let name: String
        let value: String
        /// From 0 to 1.
        let fraction: Double
        let heat: Heat
        /// The heat in a word.
        let remark: String

        public var id: String { name }

        public init(name: String, value: String, fraction: Double, heat: Heat, remark: String) {
            self.name = name
            self.value = value
            self.fraction = fraction
            self.heat = heat
            self.remark = remark
        }
    }

    @Environment(\.theme) private var theme
    let entries: [Entry]

    public init(_ entries: [Entry]) {
        self.entries = entries
    }

    public var body: some View {
        AnyView(theme.temperatures(self))
    }
}

extension View {
    /// Makes one temperature a single thing to hear.
    func represents(_ entry: TemperatureList.Entry) -> some View {
        accessibilityElement(children: .ignore)
            .accessibilityLabel(entry.name)
            .accessibilityValue("\(entry.value), \(entry.remark)")
    }
}
