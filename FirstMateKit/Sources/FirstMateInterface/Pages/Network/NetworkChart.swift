import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct NetworkChart: View {
    /// In bytes per second. Keeps background chatter from looking like heavy use.
    static let lowestCeiling = 100_000.0

    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<NetworkReading>
    let wording: NetworkWording

    var body: some View {
        let voice = wording.voice, color = theme.palette.hue(of: .network)
        HistoryChartCard(
            wording.chartTitle,
            snapshot: snapshot,
            apps: AppFigure(
                rankingTitle: wording.rankingTitle,
                color: color,
                format: ByteText.rateText,
                axisLabel: ByteText.axisRate,
                ceiling: { ChartPeriod.rateCeiling(above: $0, least: Self.lowestCeiling) }
            )
        ) { period in
            ChartFigures(
                series: [
                    period.series(wording.downLabel, .networkDown, color: color, voice: voice, format: ByteText.rateText),
                    period.series(
                        wording.upLabel, .networkUp,
                        color: theme.palette.secondSeries, voice: voice, format: ByteText.rateText
                    ),
                ],
                ceiling: period.rateCeiling(over: [.networkDown, .networkUp], least: Self.lowestCeiling),
                valueLabel: ByteText.axisRate
            )
        }
    }
}
