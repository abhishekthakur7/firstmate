import FirstMateReadings
import Foundation

/// The apps that weighed most on the Mac today, from saved history.
struct TopAppsToday {
    enum Measure: CaseIterable {
        case processor, energy, network, disk

        var reading: ReadingID {
            switch self {
            case .processor: CPUReading.id
            case .energy: EnergyReading.id
            case .network: NetworkReading.id
            case .disk: DiskReading.id
            }
        }

        /// The Mac's own rates, and the amounts they add up to. Empty for figures that are not amounts of data.
        fileprivate var series: (rates: [SeriesID], amounts: [SeriesID]) {
            switch self {
            case .processor, .energy: ([], [])
            case .network: ([.networkDown, .networkUp], [.networkReceived, .networkSent])
            case .disk: ([.diskReading, .diskWriting], [.diskRead, .diskWritten])
            }
        }
    }

    struct Entry {
        let measure: Measure
        let app: AppIdentity
        /// In the unit that the reading ranks apps by.
        let average: Double
        /// Bytes. `nil` where the figures do not support a total.
        let estimatedTotal: Double?
    }

    /// Nil when saved history could not be read, so that nothing is known of the day.
    let coverage: HistoryCoverage?
    /// The date of the day's first reading.
    let beginning: Date?
    /// Leaves out whatever no app leads in.
    let entries: [Entry]

    init(from history: HistoryLibrary, at now: Date) async {
        var entries: [Entry] = []
        var beginning: Date?
        for measure in Measure.allCases {
            let excerpt = await history.samples(of: measure.reading, over: .today, endingAt: now)
            guard case .read(let samples) = excerpt else {
                self.entries = []
                self.beginning = nil
                coverage = nil
                return
            }
            beginning = [beginning, samples.first?.date].compactMap(\.self).min()
            if let entry = Entry(leading: measure, in: samples) { entries.append(entry) }
        }
        self.entries = entries
        self.beginning = beginning
        coverage = HistoryPeriod.today.coverage(
            ofReadingsFrom: beginning, at: now, keeping: history.retention, calendar: .current
        )
    }
}

extension TopAppsToday.Entry {
    fileprivate init?(leading measure: TopAppsToday.Measure, in samples: [ReadingSample]) {
        guard let leader = AppRanking(of: samples).leader else { return nil }
        let series = measure.series
        self.init(
            measure: measure,
            app: leader.app,
            average: leader.average,
            estimatedTotal: leader.estimatedAmount(
                rates: series.rates.compactMap { SeriesSummary(of: $0, in: samples) },
                amounts: series.amounts.compactMap { SeriesSummary(of: $0, in: samples) }
            )
        )
    }
}
