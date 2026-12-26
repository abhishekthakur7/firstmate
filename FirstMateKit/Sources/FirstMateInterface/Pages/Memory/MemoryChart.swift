import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct MemoryChart: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<MemoryReading>
    let wording: MemoryWording

    var body: some View {
        let color = theme.palette.hue(of: .memory)
        HistoryChartCard(wording.chartTitle, snapshot: snapshot) { period in
            TimelineChart(
                series: [
                    period.series(
                        wording.usedSeries, .memoryUsed, color: color, voice: wording.voice, format: \.wholePercent
                    ),
                ],
                period: period,
                ceiling: 100,
                voice: wording.voice,
                valueLabel: \.wholePercent
            )
        } side: { period in
            Ranking(
                title: "Most memory",
                period: period,
                voice: wording.voice,
                color: color
            ) { wording.amount($0).text }
        }
    }
}
