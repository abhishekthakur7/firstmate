import Foundation
import os
import Testing
@testable import FirstMateReadings
@testable import FirstMateStorage

final class StoredHistoryTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "FirstMate-\(UUID())")
    private let now = Date.now
    private let uptime = OSAllocatedUnfairLock(initialState: ContinuousClock.now)
    private static let day: TimeInterval = 86_400
    private static let recentSpan: TimeInterval = 240

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    @Test func everyQuerySpanIsThinnedToAFewHundredSamples() async {
        let history = history(keeping: .week)
        // A loop, so that all the spans read one history: recording it is the slow part.
        await record(days: 8, in: history)
        for (days, expected) in [(0.5, 360), (1, 288), (2, 576), (7, 336)] {
            let samples = await history.samples(of: .test, since: now.addingTimeInterval(-days * Self.day)).contents
            #expect(abs(samples.count - expected) <= 1)
        }
    }

    @Test(arguments: [(minutesIn: 0, expectedSlotsLost: 0), (1, 1)])
    func queryOmitsOnlySlotThatBeganBeforeItsStart(minutesIn: Double, expectedSlotsLost: Int) async {
        let history = history(keeping: .week)
        let slotStart = SampleThinner.start(ofSlotAt: now.addingTimeInterval(-6 * 3600), length: 120)
        // Six hours back is read in two-minute slots, each of four of these readings.
        for index in -300..<300 {
            await history.record(.test(at: slotStart.timeIntervalSince1970 + Double(index) * 30, value: 5))
        }
        let samples = await history.samples(of: .test, since: slotStart.addingTimeInterval(minutesIn * 60)).contents
        #expect(SeriesSummary(of: .test, in: samples)?.sum == Double(300 - expectedSlotsLost * 4) * 5)
    }

    @Test func samplesOlderThanRetentionAreDropped() async {
        let history = history(keeping: .week)
        await record(days: 4, in: history)
        await history.setRetention(.oneDay)
        await history.setRetention(.week)
        let oldest = await history.samples(of: .test, since: now.addingTimeInterval(-7 * Self.day)).contents.first?.date
        #expect(oldest.map { now.timeIntervalSince($0) <= Self.day } == true)
    }

    /// A reading that began before the Mac slept is recorded as it wakes, under its old date.
    @Test func readingRecordedLateDoesNotPutOffPruning() async {
        let history = history(keeping: .oneDay)
        await record(days: 2, in: history)
        advanceUptime(by: 900)
        await history.record(.test(at: now.timeIntervalSince1970, value: 50))
        for minute in 16...60 {
            await history.record(.test(at: now.timeIntervalSince1970 + Double(minute) * 60, value: 50))
            advanceUptime(by: 60)
        }
        let samples = await history.samples(of: .test, since: now.addingTimeInterval(-1.5 * Self.day)).contents
        let oldest = samples.first?.date
        #expect(oldest.map { now.timeIntervalSince($0) <= Self.day - 1800 } == true)
    }

    @Test func slotInterruptedByQuittingIsFinishedAfterRelaunch() async {
        let start = SampleThinner.start(ofSlotAt: now.addingTimeInterval(-3600), length: 1800)
        // Ten readings in one half-hour slot, then ten more in it and ten in the next.
        let beforeQuitting = history(keeping: .week)
        for minute in 0..<10 {
            await beforeQuitting.record(.test(at: start.timeIntervalSince1970 + Double(minute) * 60, value: 40))
        }
        await beforeQuitting.close()

        let afterRelaunch = history(keeping: .week)
        for minute in 20..<40 {
            await afterRelaunch.record(.test(at: start.timeIntervalSince1970 + Double(minute) * 60, value: 10))
        }
        let samples = await afterRelaunch.samples(of: .test, since: now.addingTimeInterval(-7 * Self.day)).contents
        #expect(samples.map(\.count) == [20, 10])
        #expect(samples.first?.series[.test] == 25)
    }

    @Test func turningHistoryOffKeepsOnlyRecentSamplesInMemory() async throws {
        let history = history(keeping: .twoDays)
        await record(days: 1, in: history)
        #expect(await history.bytesUsed() > 0)

        await history.setRetention(.off)
        await history.record(.test(at: now.timeIntervalSince1970 + 1, value: 5))
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty)
        let samples = await history.samples(of: .test, since: now.addingTimeInterval(-Self.day)).contents
        #expect(samples.last?.series[.test] == 5)
        #expect(samples.allSatisfy { now.timeIntervalSince($0.date) <= Self.recentSpan })
    }

    @Test func alertsAreDeletedWithTheHistoryTheyBelongTo() async {
        let history = history(keeping: .twoDays)
        for age in [3, 1.5, 0.5] { await history.record(alert(at: now.addingTimeInterval(-age * Self.day))) }
        // Newest first, without the one older than the retention.
        #expect(await history.alerts().contents.map { now.timeIntervalSince($0.date) < Self.day } == [true, false])

        await history.setRetention(.oneDay)
        await history.setRetention(.week)
        #expect(await history.alerts().contents.count == 1)

        await history.setRetention(.off)
        #expect(await history.alerts().contents.isEmpty)
        await history.record(alert(at: now))
        #expect(await history.alerts().contents.count == 1)
        await history.setRetention(.oneDay)
        #expect(await history.alerts().contents.count == 1)
        await history.clear()
        #expect(await history.alerts().contents.isEmpty)
    }

    @Test(arguments: [(secondsLater: 30.0, opens: false), (90, true), (-3600, true)])
    func failedOpeningIsTriedAgainOnlyAMinuteApart(secondsLater: Double, opens: Bool) async throws {
        let history = history(keeping: .week)
        try blockFolder()
        await history.record(.test(at: now.timeIntervalSince1970, value: 5))
        try FileManager.default.removeItem(at: folder)
        await history.record(.test(at: now.timeIntervalSince1970 + secondsLater, value: 5))
        #expect((await history.bytesUsed() > 0) == opens)
    }

    @Test func failedOpeningIsNoEmptyHistory() async throws {
        let history = history(keeping: .week)
        try blockFolder()
        await history.record(.test(at: now.timeIntervalSince1970, value: 5))
        #expect(await isUnreadable(history, since: Self.day))
        #expect(await history.alerts().isUnreadable)
        #expect(await !isUnreadable(history, since: Self.recentSpan))
        await history.setRetention(.off)
        #expect(await !isUnreadable(history, since: Self.day))
        #expect(await !history.alerts().isUnreadable)
    }

    @Test func failedReadIsNoEmptyHistory() async throws {
        let history = history(keeping: .week)
        await history.record(.test(at: now.timeIntervalSince1970, value: 5))
        #expect(await !isUnreadable(history, since: Self.day))
        #expect(await !history.alerts().isUnreadable)
        let other = try SQLiteConnection(at: folder.appending(path: "History.sqlite"))
        try other.execute("ALTER TABLE sample RENAME TO mislaid; ALTER TABLE alert RENAME TO mislaidToo")
        #expect(await isUnreadable(history, since: Self.day))
        #expect(await history.alerts().isUnreadable)
    }

    @Test(arguments: [true, false])
    func openingIsNotTriedAgainOnceSavingStops(byClosing: Bool) async throws {
        let history = history(keeping: .week)
        try blockFolder()
        await history.record(.test(at: now.timeIntervalSince1970, value: 5))
        if byClosing { await history.close() } else { await history.setRetention(.off) }
        try FileManager.default.removeItem(at: folder)
        await history.record(.test(at: now.timeIntervalSince1970 + 90, value: 5))
        #expect(await history.bytesUsed() == 0)
    }

    @Test func lateOpeningCatchesUpWithoutDisorderingLiveSamples() async throws {
        let start = now.timeIntervalSince1970
        let beforeQuitting = history(keeping: .week)
        await beforeQuitting.record(.test(at: start - 3 * Self.day, value: 1))
        await beforeQuitting.record(.test(at: start - 120, value: 2))
        await beforeQuitting.close()

        let aside = folder.appendingPathExtension("aside")
        try FileManager.default.moveItem(at: folder, to: aside)
        try blockFolder()
        let history = history(keeping: .week)
        await history.record(.test(at: start - 90, value: 3))
        await history.record(alert(at: now))
        await history.setRetention(.oneDay)
        try FileManager.default.removeItem(at: folder)
        try FileManager.default.moveItem(at: aside, to: folder)
        advanceUptime(by: 90)
        await history.record(.test(at: start, value: 4))

        let live = await history.samples(of: .test, since: now.addingTimeInterval(-Self.recentSpan)).contents
        #expect(live.map { $0.series[.test] } == [2, 3, 4])
        // Pruning waits until the clock has proved steady.
        advanceUptime(by: 600)
        await history.record(.test(at: start + 600, value: 5))
        await history.close()
        let afterRelaunch = self.history(keeping: .week)
        #expect(await afterRelaunch.alerts().contents.count == 1)
        let saved = await afterRelaunch.samples(of: .test, since: now.addingTimeInterval(-7 * Self.day)).contents
        #expect(saved.allSatisfy { now.timeIntervalSince($0.date) < Self.day })
    }

    /// A clock set forward before launch cannot be told from days without First Mate, so that one is corrected soon.
    @Test(arguments: [
        (daysOff: -30.0, atLaunch: true, hoursWrong: 3.0), (-30, false, 3), (30, true, 0.1), (30, false, 3),
    ])
    func wrongClockDeletesNoHistory(daysOff: Double, atLaunch: Bool, hoursWrong: Double) async {
        let start = now.timeIntervalSince1970
        var history = history(keeping: .week)
        // The uptime follows, so the clock is trusted by the end.
        for (hoursAgo, value) in [(12.0, 1.0), (8, 2), (4, 3)] {
            await history.record(.test(at: start - hoursAgo * 3600, value: value))
            advanceUptime(by: 4 * 3600)
        }
        if atLaunch {
            await history.close()
            history = self.history(keeping: .week)
        }
        for third in 0..<3 {
            let elapsed = Double(third) / 3 * hoursWrong * 3600
            await history.record(.test(at: start + daysOff * Self.day + elapsed, value: 9))
            advanceUptime(by: hoursWrong / 3 * 3600)
        }
        await history.setRetention(.oneDay)
        for hour in 0..<8 {
            await history.record(.test(at: start + (hoursWrong + Double(hour)) * 3600, value: 4))
            advanceUptime(by: 3600)
        }

        // Without the samples that the wrong clock dated in the future.
        let samples = await history.samples(of: .test, since: now.addingTimeInterval(-Self.day)).contents
        let values = samples.map { $0.series[.test] }
        #expect(values.prefix(3) == [1, 2, 3])
        #expect(values.dropFirst(3).allSatisfy { $0 == 4 })
    }

    @Test func settingTheClockBackDropsLiveSamplesFromTheFuture() async {
        let history = history(keeping: .off)
        await history.record(.test(at: now.timeIntervalSince1970 + 60, value: 1))
        await history.record(.test(at: now.timeIntervalSince1970, value: 2))
        let live = await history.samples(of: .test, since: now.addingTimeInterval(-60)).contents
        #expect(live.map { $0.series[.test] } == [2])
    }

    /// The first page is read on opening, the second, which holds the samples, only later.
    @Test(arguments: [0, 1])
    func damagedDatabaseIsSetAsideAndReplaced(page: Int) async throws {
        let beforeDamage = history(keeping: .week)
        await beforeDamage.record(.test(at: now.timeIntervalSince1970 - 600, value: 1))
        await beforeDamage.close()
        try damage(page: page)

        let history = history(keeping: .week)
        await history.record(.test(at: now.timeIntervalSince1970 - 1, value: 2))
        await history.record(.test(at: now.timeIntervalSince1970, value: 3))
        await history.close()
        #expect(FileManager.default.fileExists(atPath: folder.appending(path: "History.damaged.sqlite").path))
        let saved = await self.history(keeping: .week).samples(of: .test, since: now.addingTimeInterval(-3000)).contents
        #expect(saved.last?.series[.test] == 3)
    }

    @Test(arguments: [(daysOld: 1.0, isKept: true), (8, false)])
    func secondDamageReplacesOnlyAnExpiredCopy(daysOld: Double, isKept: Bool) async throws {
        let copy = folder.appending(path: "History.damaged.sqlite")
        var copies: [Data] = []
        for value in [1.0, 2] {
            let beforeDamage = history(keeping: .week)
            await beforeDamage.record(.test(at: now.timeIntervalSince1970, value: value))
            await beforeDamage.close()
            try damage(page: 0)
            let history = history(keeping: .week)
            await history.record(.test(at: now.timeIntervalSince1970, value: 3))
            await history.close()
            copies.append(try Data(contentsOf: copy))
            let changed = now.addingTimeInterval(-daysOld * Self.day)
            try FileManager.default.setAttributes([.modificationDate: changed], ofItemAtPath: copy.path)
        }
        #expect((copies[0] == copies[1]) == isKept)
    }

    @Test func oldSamplesArePrunedEvenIfNewOnesCannotBeWritten() async throws {
        let history = history(keeping: .week)
        await history.record(.test(at: now.timeIntervalSince1970 - 8 * Self.day, value: 1))
        advanceUptime(by: 8 * Self.day)
        let other = try SQLiteConnection(at: folder.appending(path: "History.sqlite"))
        try other.execute("CREATE TRIGGER refuse BEFORE INSERT ON sample BEGIN SELECT RAISE(ABORT, 'refused'); END")
        await history.record(.test(at: now.timeIntervalSince1970, value: 2))
        var count: Int?
        try other.run("SELECT COUNT(*) FROM sample") { count = $0.integer(0) }
        #expect(count == 0)
    }

    @Test func samplesThatCouldNotBeWrittenAreWrittenLater() async throws {
        let start = now.timeIntervalSince1970
        let history = history(keeping: .week)
        await history.record(.test(at: start - 120, value: 1))
        let other = try SQLiteConnection(at: folder.appending(path: "History.sqlite"))
        try other.execute("CREATE TRIGGER refuse BEFORE INSERT ON sample BEGIN SELECT RAISE(ABORT, 'refused'); END")
        await history.record(.test(at: start - 60, value: 2))
        try other.execute("DROP TRIGGER refuse")
        await history.record(.test(at: start, value: 3))
        let saved = await history.samples(of: .test, since: now.addingTimeInterval(-3000)).contents
        #expect(saved.map { $0.series[.test] } == [1, 2, 3])
    }

    @Test func namesAreDeletedWithTheLastSampleThatUsesThem() async throws {
        let kept = AppIdentity.tool(executablePath: "/usr/bin/kept")
        let history = history(keeping: .week)
        await history.record(.test(at: now.timeIntervalSince1970 - 3 * Self.day, value: 1, apps: [.editor: 1]))
        advanceUptime(by: 3 * Self.day)
        await history.record(.test(at: now.timeIntervalSince1970, value: 1, apps: [kept: 1]))
        await history.setRetention(.oneDay)
        let samples = await history.samples(of: .test, since: now.addingTimeInterval(-3000)).contents
        #expect(samples.map(\.figuresByApp) == [[kept: 1]])
        await history.close()
        let content = try Data(contentsOf: folder.appending(path: "History.sqlite"))
        #expect(content.contains(Data("/usr/bin/kept".utf8)))
        #expect(!content.contains(Data("Editor.app".utf8)))
    }

    private func isUnreadable(_ history: StoredHistory, since age: TimeInterval) async -> Bool {
        await history.samples(of: .test, since: now.addingTimeInterval(-age)).isUnreadable
    }

    private func blockFolder() throws {
        // A plain file where the folder belongs makes opening the database fail.
        try Data().write(to: folder)
    }

    private func damage(page: Int) throws {
        let handle = try FileHandle(forWritingTo: folder.appending(path: "History.sqlite"))
        try handle.seek(toOffset: UInt64(page * 4096))
        try handle.write(contentsOf: Data(repeating: 0xFF, count: 4096))
        try handle.close()
    }

    private func alert(at date: Date) -> RaisedAlert {
        RaisedAlert(.heavyWriting(.editor, bytes: 30e9), under: .standard(.heavyWriting), at: date)
    }

    private func history(keeping retention: HistoryRetention) -> StoredHistory {
        StoredHistory(folder: folder, recentSpan: Self.recentSpan, retention: retention) { [uptime] in
            uptime.withLock(\.self)
        }
    }

    private func advanceUptime(by seconds: TimeInterval) {
        uptime.withLock { $0 += .seconds(seconds) }
    }

    private func record(days: Double, in history: StoredHistory) async {
        for age in stride(from: days * Self.day, through: 0, by: -60) {
            await history.record(.test(at: now.timeIntervalSince1970 - age, value: 50, apps: [.editor: 50]))
            advanceUptime(by: 60)
        }
    }
}
