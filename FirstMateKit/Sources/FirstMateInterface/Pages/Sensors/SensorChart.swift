import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct SensorChart: View {
    @Environment(\.theme) private var theme
    @State private var processorHistory: [ReadingSample] = []
    let snapshot: ReadingSnapshot<SensorReading>
    let processor: LiveReading<CPUReading>
    let wording: SensorWording

    var body: some View {
        HistoryChartCard(wording.chartTitle, snapshot: snapshot) { period in
            TimelineChart(
                series: [
                    period.series(
                        wording.seriesName, .processorTemperature,
                        color: theme.palette.hue(of: .sensors), voice: wording.voice, format: \.temperatureText
                    ),
                ],
                period: period,
                ceiling: Self.ceiling(over: period),
                voice: wording.voice,
                valueLabel: \.temperatureText
            )
        } side: { period in
            ProcessorRanking(period: period, processor: processor, history: $processorHistory)
        }
    }

    /// Both ceilings are divisible by four, so the grid lines fall on whole degrees.
    static func ceiling(over period: ChartPeriod) -> Double {
        period.highestValue(of: [.processorTemperature]) > 100 ? 120 : 100
    }
}
