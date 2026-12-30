import FirstMateReadings
import Foundation
import Observation

/// The user's choice of how long to keep history, and what the pages read from it.
@Observable
public final class HistoryLibrary {
    private static let retentionKey = "historyDays"

    private let archive: any HistoryArchive
    private let defaults: UserDefaults

    private(set) var retention: HistoryRetention
    /// Goes up when saved samples were dropped, which puts anything read before out of date.
    private(set) var revision = 0

    public init(archive: any HistoryArchive, defaults: UserDefaults = .standard) {
        self.archive = archive
        self.defaults = defaults
        retention = Self.savedRetention(in: defaults)
    }

    public static func savedRetention(in defaults: UserDefaults = .standard) -> HistoryRetention {
        defaults.string(forKey: retentionKey).flatMap(Int.init).flatMap(HistoryRetention.init) ?? .standard
    }

    func keep(for retention: HistoryRetention) {
        self.retention = retention
        defaults.set(retention.rawValue, forKey: Self.retentionKey)
        Task {
            await archive.setRetention(retention)
            revision += 1
        }
    }

    func clear() {
        Task {
            await archive.clear()
            revision += 1
        }
    }

    var folder: URL { archive.folder }

    func bytesUsed() async -> Int {
        await archive.bytesUsed()
    }

    func samples(of reading: ReadingID, over span: TimeInterval, endingAt end: Date) async -> HistoryExcerpt {
        await archive.samples(of: reading, since: end.addingTimeInterval(-span))
    }

    /// Empty when history is off.
    func samples(of reading: ReadingID, over period: HistoryPeriod, endingAt end: Date) async -> HistoryExcerpt {
        guard retention != .off else { return .read([]) }
        return await archive.samples(of: reading, since: period.start(at: end, keeping: retention, calendar: .current))
    }

    /// Each period is read by itself, so that a short one gets the finest detail that is kept for it. If one cannot be
    /// read, none counts as read, because a damaged file may be replaced by an empty one before the next is.
    func summaries(
        of reading: ReadingID,
        over periods: [HistoryPeriod],
        at now: Date
    ) async -> [HistoryPeriod: PeriodSummary] {
        let retention = retention, calendar = Calendar.current
        guard retention != .off else { return [:] }
        var samples: [HistoryPeriod: [ReadingSample]] = [:]
        // The whole history is always read too, because it shows where the readings begin.
        for period in Set(periods).union([.kept]) {
            let start = period.start(at: now, keeping: retention, calendar: calendar)
            guard case .read(let found) = await archive.samples(of: reading, since: start) else {
                let unreadable = PeriodSummary(coverage: .unreadable, series: [:])
                return Dictionary(uniqueKeysWithValues: Set(periods).map { ($0, unreadable) })
            }
            samples[period] = found
        }
        let beginning = samples.values.compactMap(\.first?.date).min()
        return Dictionary(uniqueKeysWithValues: samples.map { period, samples in
            let coverage = period.coverage(ofReadingsFrom: beginning, at: now, keeping: retention, calendar: calendar)
            return (period, PeriodSummary(coverage: coverage, samples: samples))
        })
    }
}
