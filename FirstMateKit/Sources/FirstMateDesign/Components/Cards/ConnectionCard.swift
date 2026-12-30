import SwiftUI

public struct ConnectionCard: View {
    public struct Row: Identifiable {
        let label: String
        let value: String

        public var id: String { label }

        public init(label: String, value: String) {
            self.label = label
            self.value = value
        }
    }

    public struct Details {
        let title: String
        let rows: [Row]
        let note: String

        public init(title: String, rows: [Row], note: String) {
            self.title = title
            self.rows = rows
            self.note = note
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let symbol: String
    let interface: Row
    /// The network's name, or why it is missing. Nil for interfaces that have none, such as Ethernet.
    let network: Row?
    /// What would reveal a missing name.
    let networkAction: TitledAction?
    let signal: String?
    let address: Row
    let details: Details

    public init(
        title: String,
        symbol: String,
        interface: Row,
        network: Row?,
        networkAction: TitledAction?,
        signal: String?,
        address: Row,
        details: Details
    ) {
        self.title = title
        self.symbol = symbol
        self.interface = interface
        self.network = network
        self.networkAction = networkAction
        self.signal = signal
        self.address = address
        self.details = details
    }

    public var body: some View {
        AnyView(theme.connection(self))
    }
}
