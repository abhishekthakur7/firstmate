import SwiftUI

public struct FanList: View {
    public struct Entry: Identifiable {
        let name: String
        /// The number, or a word for a fan that stands still.
        let speed: String
        let unit: String
        let range: String
        /// From 0 to 1.
        let fraction: Double

        public var id: String { name }

        public init(name: String, speed: String, unit: String, range: String, fraction: Double) {
            self.name = name
            self.speed = speed
            self.unit = unit
            self.range = range
            self.fraction = fraction
        }
    }

    @Environment(\.theme) private var theme
    let entries: [Entry]

    public init(_ entries: [Entry]) {
        self.entries = entries
    }

    public var body: some View {
        AnyView(theme.fans(self))
    }
}
