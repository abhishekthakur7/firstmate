import SwiftUI

public struct FlagChoices: View {
    public struct Option: Identifiable {
        public let id: String
        let title: String
        let symbol: String
        let isOn: Binding<Bool>

        public init(id: String, title: String, symbol: String, isOn: Binding<Bool>) {
            self.id = id
            self.title = title
            self.symbol = symbol
            self.isOn = isOn
        }
    }

    @Environment(\.theme) private var theme
    let options: [Option]

    public init(_ options: [Option]) {
        self.options = options
    }

    public var body: some View {
        AnyView(theme.flagChoices(self))
    }
}
