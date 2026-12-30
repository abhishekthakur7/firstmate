import FirstMateDesign
import FirstMateReadings

struct PeriodSummary {
    /// Nil when saved history could not be read, so that there are no figures.
    let coverage: HistoryCoverage?
    let series: [SeriesID: SeriesSummary]
}

extension PeriodSummary {
    init(coverage: HistoryCoverage, samples: [ReadingSample]) {
        let series = Set(samples.flatMap(\.series.keys))
        self.init(coverage: coverage, series: series.reduce(into: [:]) { summaries, id in
            summaries[id] = SeriesSummary(of: id, in: samples)
        })
    }

    /// What the figures cover, or that there are none.
    func title(in voice: Voice) -> String {
        coverage?.title(in: voice) ?? voice.pick(plain: "History can’t be read", terse: "History unreadable")
    }

    /// The title after the name of the figures it is about, as in "Average: last 24 hours".
    func note(on figures: String, in voice: Voice) -> String {
        coverage.map { "\(figures): \($0.title(in: voice).lowercasedFirst)" } ?? title(in: voice)
    }
}
