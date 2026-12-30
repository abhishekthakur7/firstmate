import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct DiskChart: View {
    /// In bytes per second. Keeps background chatter from looking like heavy use.
    static let lowestCeiling = 1_000_000.0

    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<DiskReading>
    let wording: DiskWording

    var body: some View {
        let voice = wording.voice, color = theme.palette.hue(of: .disk)
        HistoryChartCard(
            wording.chartTitle,
            snapshot: snapshot,
            apps: AppFigure(
                rankingTitle: wording.rankingTitle,
                color: color,
                format: ByteText.rateText,
                axisLabel: ByteText.axisRate,
                ceiling: { ChartPeriod.rateCeiling(above: $0, least: Self.lowestCeiling) }
            ),
            unavailable: wording.chartUnavailable
        ) { period in
            ChartFigures(
                series: [
                    period.series(
                        wording.readingLabel, .diskReading, color: color, voice: voice, format: ByteText.rateText
                    ),
                    period.series(
                        wording.writingLabel, .diskWriting,
                        color: theme.palette.secondSeries, voice: voice, format: ByteText.rateText
                    ),
                ],
                ceiling: period.rateCeiling(over: [.diskReading, .diskWriting], least: Self.lowestCeiling),
                valueLabel: ByteText.axisRate
            )
        }
    }
}
