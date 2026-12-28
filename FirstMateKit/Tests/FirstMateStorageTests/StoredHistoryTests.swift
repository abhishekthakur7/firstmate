import Foundation
import Testing
@testable import FirstMateReadings
@testable import FirstMateStorage

final class StoredHistoryTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "FirstMate-\(UUID())")
    private let now = Date.now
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
            let samples = await history.samples(of: .test, since: now.addingTimeInterval(-days * Self.day))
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
        let samples = await history.samples(of: .test, since: slotStart.addingTimeInterval(minutesIn * 60))
        #expect(SeriesSummary(of: .test, in: samples)?.sum == Double(300 - expectedSlotsLost * 4) * 5)
    }

    @Test func samplesOlderThanRetentionAreDropped() async {
        let history = history(keeping: .week)
        await record(days: 4, in: history)
        await history.setRetention(.oneDay)
        await history.setRetention(.week)
        let oldest = await history.samples(of: .test, since: now.addingTimeInterval(-7 * Self.day)).first?.date
        #expect(oldest.map { now.timeIntervalSince($0) <= Self.day } == true)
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
        let samples = await afterRelaunch.samples(of: .test, since: now.addingTimeInterval(-7 * Self.day))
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
        let samples = await history.samples(of: .test, since: now.addingTimeInterval(-Self.day))
        #expect(samples.last?.series[.test] == 5)
        #expect(samples.allSatisfy { now.timeIntervalSince($0.date) <= Self.recentSpan })
    }

    @Test func alertsAreDeletedWithTheHistoryTheyBelongTo() async {
        let history = history(keeping: .twoDays)
        for age in [3, 1.5, 0.5] { await history.record(alert(at: now.addingTimeInterval(-age * Self.day))) }
        // Newest first, without the one older than the retention.
        #expect(await history.alerts().map { now.timeIntervalSince($0.date) < Self.day } == [true, false])

        await history.setRetention(.oneDay)
        await history.setRetention(.week)
        #expect(await history.alerts().count == 1)

        await history.setRetention(.off)
        #expect(await history.alerts().isEmpty)
        await history.record(alert(at: now))
        #expect(await history.alerts().count == 1)
        await history.setRetention(.oneDay)
        #expect(await history.alerts().count == 1)
        await history.clear()
        #expect(await history.alerts().isEmpty)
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
        await history.record(.test(at: start, value: 4))

        let live = await history.samples(of: .test, since: now.addingTimeInterval(-Self.recentSpan))
        #expect(live.map { $0.series[.test] } == [2, 3, 4])
        await history.close()
        let afterRelaunch = self.history(keeping: .week)
        #expect(await afterRelaunch.alerts().count == 1)
        let saved = await afterRelaunch.samples(of: .test, since: now.addingTimeInterval(-7 * Self.day))
        #expect(saved.allSatisfy { now.timeIntervalSince($0.date) < Self.day })
    }

    private func blockFolder() throws {
        // A plain file where the folder belongs makes opening the database fail.
        try Data().write(to: folder)
    }

    private func alert(at date: Date) -> RaisedAlert {
        RaisedAlert(.heavyWriting(.editor, bytes: 30e9), under: .standard(.heavyWriting), at: date)
    }

    private func history(keeping retention: HistoryRetention) -> StoredHistory {
        StoredHistory(folder: folder, recentSpan: Self.recentSpan, retention: retention)
    }

    private func record(days: Double, in history: StoredHistory) async {
        for age in stride(from: days * Self.day, through: 0, by: -60) {
            await history.record(.test(at: now.timeIntervalSince1970 - age, value: 50, apps: [.editor: 50]))
        }
    }
}
