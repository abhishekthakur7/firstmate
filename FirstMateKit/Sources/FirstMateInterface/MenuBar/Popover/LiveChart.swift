import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct LiveChart<Value: Reading>: View {
    @Environment(\.theme) private var theme
    private let period: ChartPeriod
    private let ceiling: Double
    private let valueLabel: (Double) -> String
    private let series: (ChartPeriod) -> [TimelineChart.Series]

    init(
        snapshot: ReadingSnapshot<Value>,
        ceiling: (ChartPeriod) -> Double,
        valueLabel: @escaping (Double) -> String,
        series: @escaping (ChartPeriod) -> [TimelineChart.Series]
    ) {
        period = ChartPeriod(range: .live, end: snapshot.current.date, samples: snapshot.recent)
        self.ceiling = ceiling(period)
        self.valueLabel = valueLabel
        self.series = series
    }

    var body: some View {
        TimelineChart(
            series: series(period),
            period: period,
            ceiling: ceiling,
            voice: theme.voice,
            valueLabel: valueLabel
        )
    }
}
