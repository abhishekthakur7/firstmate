import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct TodayCard<Value: Reading>: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<Value>
    let series: SeriesID
    var supplement: PeriodCard.Supplement?
    let valueLabel: (Double) -> String

    var body: some View {
        HistorySummaryReader(over: .today, of: snapshot) { summary in
            let today = summary(.today), figures = today.series[series]
            PeriodCard(
                title: today.coverage.title(in: theme.voice),
                average: figures.map { valueLabel($0.average) } ?? "–",
                peak: figures.map { valueLabel($0.peak) } ?? "–",
                peakTime: figures?.peakDate.timeText ?? "–",
                supplement: supplement
            )
        }
    }
}
