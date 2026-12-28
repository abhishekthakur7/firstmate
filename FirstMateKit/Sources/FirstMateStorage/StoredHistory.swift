import FirstMateReadings
import Foundation
import os

/// Keeps history on disk, and the last few minutes also in memory. Live charts therefore cause no disk reads,
/// and still work when saving is off or the disk fails.
public actor StoredHistory: HistoryArchive, AlertLog {
    private struct ThinnerKey: Hashable {
        let reading: ReadingID
        let detail: HistoryDetail
    }

    private static let writeInterval: TimeInterval = 60
    private static let pruneInterval: TimeInterval = 600
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "history")

    public nonisolated let folder: URL
    private let file: URL
    private let recentSpan: TimeInterval
    private let recent: RecentHistory
    private var retention: HistoryRetention
    /// Stays true while opening fails, so that it is tried again. Having no database is not enough to go by:
    /// that is also so when saving is off or was closed.
    private var needsOpening = true
    /// By the date of the newest sample.
    private var lastOpening = Date.distantPast
    private var database: HistoryDatabase?
    private var thinners: [ThinnerKey: SampleThinner] = [:]
    private var unsavedSamples: [HistoryDetail: [ReadingSample]] = [:]
    /// Alerts raised while there is no database.
    private var unsavedAlerts: [RaisedAlert] = []
    private var newestDate: Date?
    private var lastWrite = Date.distantPast
    private var lastPrune = Date.distantPast

    public init(folder: URL, recentSpan: TimeInterval, retention: HistoryRetention) {
        self.folder = folder
        file = folder.appending(path: "History.sqlite")
        self.recentSpan = recentSpan
        self.retention = retention
        recent = RecentHistory(span: recentSpan)
    }

    public func record(_ sample: ReadingSample) async {
        newestDate = sample.date
        await openIfNeeded()
        if database != nil {
            unsavedSamples[.everyReading, default: []].append(sample)
            thin(sample)
            if abs(sample.date.timeIntervalSince(lastWrite)) >= Self.writeInterval { write() }
        }
        await recent.record(sample)
    }

    public func samples(of reading: ReadingID, since date: Date) async -> [ReadingSample] {
        await openIfNeeded()
        let age = (newestDate ?? .now).timeIntervalSince(date)
        // The extra second allows for rounding, so that live charts never cause a disk read.
        guard let database, age > recentSpan + 1 else { return await recent.samples(of: reading, since: date) }

        write()
        let detail = HistoryDetail.finest(reaching: age)
        let saved = attempt("read") { try database.samples(of: reading, at: detail, since: date) } ?? []
        let unfinished = thinners[ThinnerKey(reading: reading, detail: detail)]?.unfinished
        return saved + [unfinished].compactMap(\.self).filter { $0.date >= date }
    }

    public func record(_ alert: RaisedAlert) async {
        await openIfNeeded()
        if database == nil { unsavedAlerts.append(alert) } else { save([alert]) }
    }

    public func alerts() async -> [RaisedAlert] {
        await openIfNeeded()
        guard let database else { return unsavedAlerts.reversed() }
        return attempt("read") { try database.alerts(since: .now.addingTimeInterval(-retention.span)) } ?? []
    }

    public func setRetention(_ retention: HistoryRetention) async {
        await openIfNeeded()
        let previous = self.retention
        self.retention = retention
        if retention == .off {
            discard()
        } else if previous == .off {
            await openAnew()
        } else if retention.span < previous.span {
            write()
            prune()
            attempt("compact") { try database?.compact() }
        }
    }

    public func clear() async {
        discard()
        await openAnew()
    }

    public func bytesUsed() -> Int {
        HistoryDatabase.bytesUsed(at: file)
    }

    /// Later samples are kept only in memory.
    public func close() {
        write()
        database = nil
        needsOpening = false
    }

    private func save(_ alerts: [RaisedAlert]) {
        for alert in alerts { attempt("write") { try database?.insert(alert) } }
    }

    private func thin(_ sample: ReadingSample) {
        for detail in HistoryDetail.allCases where detail != .everyReading {
            let key = ThinnerKey(reading: sample.reading, detail: detail)
            let finished = thinners[key, default: SampleThinner(reading: sample.reading, slotLength: detail.slot)]
                .add(sample)
            if let finished { unsavedSamples[detail, default: []].append(finished) }
        }
    }

    private func write() {
        guard let database, let newestDate, !unsavedSamples.isEmpty else { return }
        attempt("write") { try database.insert(unsavedSamples) }
        unsavedSamples = [:]
        lastWrite = newestDate
        if abs(newestDate.timeIntervalSince(lastPrune)) >= Self.pruneInterval { prune() }
    }

    private func prune() {
        guard let database else { return }
        let now = newestDate ?? .now
        attempt("prune") { try database.prune(keeping: retention, now: now) }
        lastPrune = now
    }

    private func discard() {
        database = nil
        thinners = [:]
        unsavedSamples = [:]
        unsavedAlerts = []
        HistoryDatabase.remove(at: file)
    }

    /// At once, however recently opening failed, because the user asked for this.
    private func openAnew() async {
        needsOpening = true
        lastOpening = .distantPast
        await openIfNeeded()
    }

    private func openIfNeeded() async {
        guard needsOpening else { return }
        guard retention != .off else {
            needsOpening = false
            return HistoryDatabase.remove(at: file)
        }
        // Spaced out, because an attempt can block for as long as SQLite waits for another process's lock.
        let now = newestDate ?? .now
        guard abs(now.timeIntervalSince(lastOpening)) >= Self.writeInterval else { return }
        lastOpening = now
        database = attempt("open") { try HistoryDatabase.openOrReplaceIfDamaged(at: file) }
        guard database != nil else { return }
        needsOpening = false
        save(unsavedAlerts)
        unsavedAlerts = []
        await recent.restore(resumeUnfinishedSlots())
    }

    /// Slots that were unfinished when First Mate quit exist on disk only as single readings. Thinning those
    /// again continues the slots. Returns the samples recent enough to keep in memory.
    private func resumeUnfinishedSlots() -> [ReadingSample] {
        guard let database, let newestDate = attempt("read", { try database.newestDate() }) ?? nil else { return [] }
        let start = SampleThinner.start(ofSlotAt: newestDate, length: HistoryDetail.halfHour.slot)
        let since = min(start, newestDate.addingTimeInterval(-recentSpan))
        let samples = attempt("read") { try database.samples(at: .everyReading, since: since) } ?? []
        for sample in samples where sample.date >= start { thin(sample) }
        let oldest = Date.now.addingTimeInterval(-recentSpan)
        return samples.filter { $0.date > oldest }
    }

    @discardableResult
    private func attempt<Result>(_ task: String, _ body: () throws -> Result) -> Result? {
        do {
            return try body()
        } catch {
            Self.log.error("Could not \(task, privacy: .public) history: \(String(describing: error), privacy: .public)")
            return nil
        }
    }
}
