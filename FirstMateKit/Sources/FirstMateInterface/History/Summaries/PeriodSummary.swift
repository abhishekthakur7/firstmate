import FirstMateReadings

struct PeriodSummary {
    let coverage: HistoryCoverage
    let series: [SeriesID: SeriesSummary]
}

extension PeriodSummary {
    init(coverage: HistoryCoverage, samples: [ReadingSample]) {
        let series = Set(samples.flatMap(\.series.keys))
        self.init(coverage: coverage, series: series.reduce(into: [:]) { summaries, id in
            summaries[id] = SeriesSummary(of: id, in: samples)
        })
    }
}
