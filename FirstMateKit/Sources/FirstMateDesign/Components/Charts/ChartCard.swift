import SwiftUI

private struct ChartTitleKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    /// What VoiceOver calls the chart. Nil where no title is near, and the chart goes by its series.
    public var chartTitle: String? {
        get { self[ChartTitleKey.self] }
        set { self[ChartTitleKey.self] = newValue }
    }
}

public struct ChartCard<Chart: View, Side: View>: View {
    @State private var width: CGFloat = 0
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
                chart.environment(\.chartTitle, title)
                side.frame(width: min(max(190, width * 0.28), 240))
            }
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        }
    }
}
