import SwiftUI

public struct ChartTip: View {
    public struct Figure: Identifiable {
        let name: String
        let value: String
        /// Nil when it reads the same as the value.
        let peak: String?
        let color: Color

        public var id: String { name }
    }

    @Environment(\.theme) private var theme
    let title: String
    let figures: [Figure]

    public var body: some View {
        AnyView(theme.chartTip(self))
    }
}
