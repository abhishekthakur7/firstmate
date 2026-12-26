import SwiftUI

public struct FlowFigures: View {
    public struct Flow {
        let label: String
        let value: String
        let unit: String
        let color: Color

        public init(label: String, value: String, unit: String, color: Color) {
            self.label = label
            self.value = value
            self.unit = unit
            self.color = color
        }
    }

    @Environment(\.theme) private var theme
    let incoming: Flow
    let outgoing: Flow

    public init(incoming: Flow, outgoing: Flow) {
        self.incoming = incoming
        self.outgoing = outgoing
    }

    public var body: some View {
        AnyView(theme.flow(self))
    }
}
