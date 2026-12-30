import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct SensorChart: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<SensorReading>
    let processor: LiveReading<CPUReading>
    let wording: SensorWording

    var body: some View {
        HistoryChartCard(wording.chartTitle, snapshot: snapshot, unavailable: wording.chartUnavailable) { period in
            ChartFigures(
                series: [
                    period.series(
                        wording.seriesName, .processorTemperature,
                        color: theme.palette.hue(of: .sensors), voice: wording.voice, format: \.temperatureText
                    ),
                ],
                ceiling: Self.ceiling(over: period),
                valueLabel: \.temperatureText
            )
        } side: { period, pointer, restingAge in
            ProcessorRanking(period: period, processor: processor, pointer: pointer, restingAge: restingAge)
        }
    }

    /// Both ceilings are divisible by four, so the grid lines fall on whole degrees.
    static func ceiling(over period: ChartPeriod) -> Double {
        period.highestValue(of: [.processorTemperature]) > 100 ? 120 : 100
    }
}
