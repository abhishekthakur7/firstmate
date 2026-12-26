import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct ChartPeriod {
    let range: HistoryRange
    let end: Date
    /// Oldest first.
    let samples: [ReadingSample]
    /// Seconds from the pointer to `end`. The chart sets it.
    var pointedAge = Binding<TimeInterval?>.constant(nil)

    var span: TimeInterval { range.span ?? Monitor.liveSpan }

    func points(of series: SeriesID) -> [TimelineChart.Point] {
        samples.compactMap { sample in
            sample.series[series].map { TimelineChart.Point(age: end.timeIntervalSince(sample.date), value: $0) }
        }
    }

    func summary(of series: SeriesID) -> SeriesSummary? {
        SeriesSummary(of: series, in: samples)
    }

    /// Reads on from a title such as "Most processor".
    func subtitle(in voice: Voice) -> String {
        guard range != .live else {
            return voice.pick(plain: "over the last 4 minutes", terse: "Last 4 minutes")
        }
        return voice.pick(plain: "over the last \(range.name)", terse: "Average over \(range.name)")
    }
}
