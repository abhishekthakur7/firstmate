import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct CPUChart: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<CPUReading>
    let wording: CPUWording

    var body: some View {
        HistoryChartCard(wording.chartTitle, snapshot: snapshot, apps: Self.appFigure(in: theme)) { period in
            ChartFigures(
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
                ceiling: 100,
                valueLabel: \.wholePercent
            )
        }
    }

    /// In percent of one core, so an app that keeps several busy goes beyond 100.
    static func appFigure(in theme: any Theme) -> AppFigure {
        AppFigure(
            rankingTitle: CPUWording(voice: theme.voice).rankingTitle,
            color: theme.palette.hue(of: .cpu),
            format: { $0.percent(decimals: theme.metrics.figureDecimals) },
            axisLabel: \.wholePercent,
            ceiling: { max(($0 / 100).rounded(.up), 1) * 100 }
        )
    }
}
