import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct CPUChart: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<CPUReading>
    let wording: CPUWording

    var body: some View {
        HistoryChartCard(wording.chartTitle, snapshot: snapshot) { period in
            TimelineChart(
                series: [
                    period.series(
                        "Total", .cpuTotal,
                        color: theme.palette.hue(of: .cpu), voice: wording.voice, format: \.wholePercent
                    ),
                    period.series(
                        "System", .cpuSystem,
                        color: theme.palette.secondSeries, voice: wording.voice, format: \.wholePercent
                    ),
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
                color: theme.palette.hue(of: .cpu)
            ) { $0.percent(decimals: theme.metrics.figureDecimals) }
        }
    }
}
