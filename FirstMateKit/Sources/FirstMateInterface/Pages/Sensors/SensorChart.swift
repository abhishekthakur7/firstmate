import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct SensorChart: View {
    private struct Request: Hashable {
        let range: HistoryRange
        let end: Date

        init(_ period: ChartPeriod) {
            range = period.range
            end = period.end
        }
    }

    @Environment(\.theme) private var theme
    @Environment(HistoryLibrary.self) private var history
    /// A range's samples stay until newer ones for it are read, so the list does not empty each time the period
    /// moves on, and they are never listed under another range.
    @State private var processorHistory: (range: HistoryRange, samples: [ReadingSample])?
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
            // Attached to the chart, because the list beside it is recreated whenever the pointer enters or leaves.
            .task(id: period.range == .live ? nil : Request(period)) { await loadProcessorHistory(for: period) }
        } side: { period in
            ProcessorRanking(
                period: period,
                processor: processor,
                history: processorHistory.flatMap { $0.range == period.range ? $0.samples : nil }
            )
        }
    }

    private func loadProcessorHistory(for period: ChartPeriod) async {
        guard let span = period.range.span else { return processorHistory = nil }
        let samples = await history.samples(of: CPUReading.id, over: span, endingAt: period.end)
        if !Task.isCancelled { processorHistory = (period.range, samples) }
    }

    /// Both ceilings are divisible by four, so the grid lines fall on whole degrees.
    static func ceiling(over period: ChartPeriod) -> Double {
        period.highestValue(of: [.processorTemperature]) > 100 ? 120 : 100
    }
}
