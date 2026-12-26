import SwiftUI

public struct ChartCard<Chart: View, Side: View>: View {
    private let title: String
    private let switcher: AnyView?
    private let accessory: AnyView?
    private let chart: Chart
    private let side: Side

    public init(
        _ title: String,
        switcher: AnyView?,
        accessory: AnyView?,
        @ViewBuilder chart: () -> Chart,
        @ViewBuilder side: () -> Side
    ) {
        self.title = title
        self.switcher = switcher
        self.accessory = accessory
        self.chart = chart()
        self.side = side()
    }

    public var body: some View {
        Card(title, switcher: switcher, accessory: accessory) {
            HStack(alignment: .top, spacing: 16) {
                chart
                side.frame(width: 190)
            }
        }
    }
}
