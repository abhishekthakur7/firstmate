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
    private static let nameSweepInterval: TimeInterval = 86_400
    /// For each detail. Enough for several minutes of single readings.
    private static let maximumUnsavedSamples = 2_000
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "history")

    public nonisolated let folder: URL
    private let file: URL
    private let recentSpan: TimeInterval
    private let recent: RecentHistory
    private let uptime: @Sendable () -> ContinuousClock.Instant
    private var clock = ClockTrust()
    private var retention: HistoryRetention
    /// Stays true while opening fails, so that it is tried again, and becomes true when damage is found. Having no
    /// database is not enough to go by: that is also so when saving is off or was closed.
    private var needsOpening = true
    private var isDamaged = false
    /// By the date of the newest sample.
    private var lastOpening = Date.distantPast
    private var database: HistoryDatabase?
    private var thinners: [ThinnerKey: SampleThinner] = [:]
    private var unsavedSamples: [HistoryDetail: [ReadingSample]] = [:]
    /// Alerts raised while there is no database, or that could not be written.
    private var unsavedAlerts: [RaisedAlert] = []
    private var newestDate: Date?
    private var lastWrite = Date.distantPast
    private var lastPrune = Date.distantPast
    private var lastNameSweep = Date.distantPast

    /// `uptime` must also advance while the Mac sleeps.
    public init(
        folder: URL,
        recentSpan: TimeInterval,
        retention: HistoryRetention,
        uptime: @escaping @Sendable () -> ContinuousClock.Instant = { .now }
    ) {
        self.folder = folder
        file = folder.appending(path: "History.sqlite")
        self.recentSpan = recentSpan
        self.retention = retention
        self.uptime = uptime
        recent = RecentHistory(span: recentSpan)
    }

    public func record(_ sample: ReadingSample) async {
        newestDate = sample.date
        clock.note(sample.date, at: uptime())
        await openIfNeeded()
        if database != nil {
            unsavedSamples[.everyReading, default: []].append(sample)
            thin(sample)
            if abs(sample.date.timeIntervalSince(lastWrite)) >= Self.writeInterval { write() }
        }
        await recent.record(sample)
    }

    public func samples(of reading: ReadingID, since date: Date) async -> Excerpt<ReadingSample> {
        await openIfNeeded()
        let age = (newestDate ?? .now).timeIntervalSince(date)
        // The extra second allows for rounding, so that live charts never cause a disk read.
        guard age > recentSpan + 1 else { return .read(await recent.samples(of: reading, since: date)) }
        guard let database else {
            let hasFailedToOpen = needsOpening
            let inMemory = await recent.samples(of: reading, since: date)
            return hasFailedToOpen ? .unreadable(stillInMemory: inMemory) : .read(inMemory)
        }

        write()
        let detail = HistoryDetail.finest(reaching: age)
        guard let saved = attempt("read", { try database.samples(of: reading, at: detail, since: date) }) else {
            return .unreadable(stillInMemory: await recent.samples(of: reading, since: date))
        }
        let unfinished = thinners[ThinnerKey(reading: reading, detail: detail)]?.unfinished
        return .read(saved + [unfinished].compactMap(\.self).filter { $0.date >= date })
    }

    public func record(_ alert: RaisedAlert) async {
        await openIfNeeded()
        unsavedAlerts.append(alert)
        writeAlerts()
    }

    public func alerts() async -> Excerpt<RaisedAlert> {
        await openIfNeeded()
        writeAlerts()
        let unsaved = Array(unsavedAlerts.reversed())
        guard let database else { return needsOpening ? .unreadable(stillInMemory: unsaved) : .read(unsaved) }
        let oldest = Date.now.addingTimeInterval(-retention.span)
        guard let saved = attempt("read", { try database.alerts(since: oldest) }) else {
            return .unreadable(stillInMemory: unsaved)
        }
        return .read(unsaved + saved)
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
            lastNameSweep = .distantPast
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

    private func writeAlerts() {
        guard let database else { return }
        while let alert = unsavedAlerts.first, attempt("write", { try database.insert(alert) }) != nil {
            unsavedAlerts.removeFirst()
        }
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
        lastWrite = newestDate
        if attempt("write", { try database.insert(unsavedSamples) }) != nil {
            unsavedSamples = [:]
        } else {
            unsavedSamples = unsavedSamples.mapValues { $0.suffix(Self.maximumUnsavedSamples) }
        }
        // Even after a failed write, because on a full disk pruning makes room for the next one.
        if clock.isSettled, abs(newestDate.timeIntervalSince(lastPrune)) >= Self.pruneInterval { prune() }
    }

    private func prune() {
        guard let database else { return }
        let now = newestDate ?? .now
        lastPrune = now
        attempt("prune") {
            try database.prune(keeping: retention, now: clock.safeDate(for: now))
            if clock.isSettled {
                try database.deleteSamples(after: now.addingTimeInterval(ClockTrust.tolerance))
                HistoryDatabase.removeDamaged(at: file, lastChangedBefore: now.addingTimeInterval(-retention.span))
            }
            if abs(now.timeIntervalSince(lastNameSweep)) >= Self.nameSweepInterval {
                try database.deleteUnusedNames()
                // Until the clock settles, rows that a later pruning deletes still use their names.
                if clock.isSettled { lastNameSweep = now }
            }
        }
    }

    private func discard() {
        database = nil
        isDamaged = false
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
        let oldest = clock.safeDate(for: now).addingTimeInterval(-retention.span)
        database = attempt("open") {
            if isDamaged { try HistoryDatabase.setAside(file, keepingCopyChangedSince: oldest) }
            isDamaged = false
            return try HistoryDatabase.openOrReplaceIfDamaged(at: file, keepingCopyChangedSince: oldest)
        }
        guard database != nil else { return }
        needsOpening = false
        writeAlerts()
        await recent.restore(resumeUnfinishedSlots())
    }

    /// Slots that were unfinished when First Mate quit exist on disk only as single readings. Thinning those
    /// again continues the slots. Returns the samples recent enough to keep in memory.
    private func resumeUnfinishedSlots() -> [ReadingSample] {
        guard let database, let newestDate = attempt("read", { try database.newestDate() }) ?? nil else { return [] }
        clock.noteSaved(newestDate, now: self.newestDate ?? .now)
        let start = SampleThinner.start(ofSlotAt: newestDate, length: HistoryDetail.halfHour.slot)
        let since = min(start, newestDate.addingTimeInterval(-recentSpan))
        let samples = attempt("read") { try database.samples(at: .everyReading, since: since) } ?? []
        for sample in samples where sample.date >= start { thin(sample) }
        let oldest = Date.now.addingTimeInterval(-recentSpan)
        return samples.filter { $0.date > oldest }
    }

    /// A damaged database is closed here and set aside at the next opening, when nothing uses it any more.
    @discardableResult
    private func attempt<Result>(_ task: String, _ body: () throws -> Result) -> Result? {
        do {
            return try body()
        } catch {
            Self.log.error("Could not \(task, privacy: .public) history: \(String(describing: error), privacy: .public)")
            if (error as? SQLiteConnection.Failure)?.isDamage == true {
                // The next sample then opens a new database at once, unless it is opening that failed.
                if database != nil { lastOpening = .distantPast }
                database = nil
                needsOpening = true
                isDamaged = true
            }
            return nil
        }
    }
}
