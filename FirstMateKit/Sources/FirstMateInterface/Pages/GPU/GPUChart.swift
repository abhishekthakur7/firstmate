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
        HistoryChartCard(wording.chartTitle, snapshot: snapshot) { period in
            TimelineChart(
                series: [
                    period.series("Load", .gpuLoad, color: color, voice: wording.voice, format: \.wholePercent),
                ],
                period: period,
                ceiling: 100,
                voice: wording.voice,
                valueLabel: \.wholePercent
            )
        } side: { period in
            Ranking(
                title: wording.rankingTitle,
                period: period,
                voice: wording.voice,
                color: color
            ) { $0.percent(decimals: theme.metrics.figureDecimals) }
        }
    }
}
