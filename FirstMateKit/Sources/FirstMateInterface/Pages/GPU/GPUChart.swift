import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct GPUChart: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<GPUReading>
    let wording: GPUWording

    var body: some View {
        let color = theme.palette.hue(of: .gpu)
        HistoryChartCard(
            wording.chartTitle,
            snapshot: snapshot,
            apps: AppFigure(
                rankingTitle: wording.rankingTitle,
                color: color,
                format: { $0.percent(decimals: theme.metrics.figureDecimals) },
                axisLabel: \.wholePercent,
                ceiling: { _ in 100 }
            ),
            unavailable: wording.chartUnavailable
        ) { period in
            ChartFigures(
                series: [
                    period.series("Load", .gpuLoad, color: color, voice: wording.voice, format: \.wholePercent),
                ],
                ceiling: 100,
                valueLabel: \.wholePercent
            )
        }
    }
}
