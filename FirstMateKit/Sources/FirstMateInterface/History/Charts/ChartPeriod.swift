import FirstMateDesign
import FirstMateReadings
import Foundation

struct ChartPeriod {
    struct Line {
        var points: [TimelineChart.Point]
        /// Only for samples that stand for several readings.
        var peaks: [TimelineChart.Point]
        var summary: SeriesSummary
    }

    let range: HistoryRange
    let end: Date
    /// Oldest first.
    let samples: [ReadingSample]
    let lines: [SeriesID: Line]

    init(range: HistoryRange, end: Date, samples: [ReadingSample]) {
        self.range = range
        self.end = end
        self.samples = samples
        var lines: [SeriesID: Line] = [:]
        for sample in samples {
            let age = end.timeIntervalSince(sample.date)
            for (series, value) in sample.series {
                guard let summary = SeriesSummary(of: series, in: sample) else { continue }
                if lines[series] == nil {
                    lines[series] = Line(points: [], peaks: [], summary: summary)
                } else {
                    lines[series]?.summary.add(summary)
                }
                lines[series]?.points.append(.init(age: age, value: value))
                if let peak = sample.peaks[series] { lines[series]?.peaks.append(.init(age: age, value: peak.value)) }
            }
        }
        self.lines = lines
    }

    var span: TimeInterval { range.shownSpan }

    /// The sample shown for a point in time. Nil when none was taken around then, as while the Mac was asleep.
    func sample(around age: TimeInterval) -> ReadingSample? {
        samples.nearest(to: end.addingTimeInterval(-age), within: span * 0.04)
    }

    /// Reads on from a title such as "Most processor".
    func subtitle(in voice: Voice) -> String {
        guard range != .live else {
            return voice.pick(plain: "over the last 4 minutes", terse: "Last 4 minutes")
        }
        return voice.pick(plain: "over the last \(range.name)", terse: "Average over \(range.name)")
    }

    func name(of moment: Date, in voice: Voice, joinedBy joint: String) -> String {
        guard range != .live else { return moment.formatted(date: .omitted, time: .standard) }
        let day = moment.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return day + voice.pick(plain: joint, terse: ", ") + moment.formatted(date: .omitted, time: .shortened)
    }
}
