import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct MemoryChart: View {
    private static let gigabyte = 1_073_741_824.0

    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<MemoryReading>
    let wording: MemoryWording

    var body: some View {
        let color = theme.palette.hue(of: .memory)
        HistoryChartCard(
            wording.chartTitle,
            snapshot: snapshot,
            apps: AppFigure(
                rankingTitle: "Most memory",
                color: color,
                format: { wording.amount($0).text },
                axisLabel: Self.axisAmount,
                ceiling: Self.appCeiling
            )
        ) { period in
            ChartFigures(
                series: [
                    period.series(
                        wording.usedSeries, .memoryUsed, color: color, voice: wording.voice, format: \.wholePercent
                    ),
                ],
                ceiling: 100,
                valueLabel: \.wholePercent
            )
        }
    }

    /// A power of two, so the grid lines fall on round amounts of memory. At least 128 MB, so that a small app
    /// does not look like a large one.
    private static func appCeiling(above peak: Double) -> Double {
        max(gigabyte / 8, exp2(log2(peak).rounded(.up)))
    }

    private static func axisAmount(_ bytes: Double) -> String {
        guard bytes > 0 else { return "0" }
        let isWhole = bytes.truncatingRemainder(dividingBy: gigabyte) == 0
        return ByteText.memory(bytes, decimals: isWhole ? 0 : 1).text
    }
}
