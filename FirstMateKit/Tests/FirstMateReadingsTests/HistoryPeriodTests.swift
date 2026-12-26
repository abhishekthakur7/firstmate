import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct HistoryPeriodTests {
    /// Midnight there is at 18:15 UTC, which is nobody else's midnight.
    private let kathmandu = calendar(in: "Asia/Kathmandu")

    private static func calendar(in timeZone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZone)!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0, _ second: Int = 0) -> Date {
        let parts = DateComponents(year: 2026, month: 3, day: day, hour: hour, minute: minute, second: second)
        return kathmandu.date(from: parts)!
    }

    private func coverage(
        of period: HistoryPeriod,
        from beginning: Date?,
        at now: Date,
        keeping retention: HistoryRetention = .twoDays
    ) -> HistoryCoverage {
        period.coverage(ofReadingsFrom: beginning, at: now, keeping: retention, calendar: kathmandu)
    }

    @Test func todayStartsAtTheLatestLocalMidnight() {
        func start(at now: Date) -> Date {
            HistoryPeriod.today.start(at: now, keeping: .standard, calendar: kathmandu)
        }
        #expect(start(at: date(10, 23, 59, 59)) == date(10, 0))
        #expect(start(at: date(11, 0)) == date(11, 0))
        #expect(date(11, 0).timeIntervalSince1970.truncatingRemainder(dividingBy: 86_400) == 18.25 * 3600)
    }

    @Test func todayIsLongerWhenTheClocksGoBack() throws {
        let newYork = Self.calendar(in: "America/New_York")
        let parts = DateComponents(year: 2026, month: 11, day: 1, hour: 23)
        let evening = try #require(newYork.date(from: parts))
        let start = HistoryPeriod.today.start(at: evening, keeping: .standard, calendar: newYork)
        #expect(evening.timeIntervalSince(start) == 24 * 3600)
    }

    @Test func aPeriodIsNamedOnlyOnceReadingsReachItsStart() {
        let beginning = date(10, 16, 10)
        #expect(coverage(of: .today, from: beginning, at: date(10, 23, 59)) == .since(beginning))
        #expect(coverage(of: .today, from: beginning, at: date(11, 0)) == .today)
        #expect(coverage(of: .lastDay, from: beginning, at: date(11, 12)) == .since(beginning))
        #expect(coverage(of: .lastDay, from: beginning, at: date(11, 16, 10)) == .days(1))
        #expect(coverage(of: .kept, from: beginning, at: date(11, 16, 10)) == .since(beginning))
        #expect(coverage(of: .kept, from: beginning, at: date(12, 16, 10)) == .days(2))
    }

    /// At eleven at night today is read in slots of five minutes.
    @Test func todayForgivesNoMoreThanOneSlotAtItsStart() {
        #expect(coverage(of: .today, from: date(10, 0, 2, 30), at: date(10, 23)) == .today)
        #expect(coverage(of: .today, from: date(10, 0, 6), at: date(10, 23)) == .since(date(10, 0, 6)))
    }

    @Test func withoutHistoryEveryPeriodStartsAtLaunch() {
        for period in [HistoryPeriod.today, .lastDay, .kept] {
            #expect(coverage(of: period, from: nil, at: date(10, 12), keeping: .off) == .sinceLaunch)
        }
    }
}
