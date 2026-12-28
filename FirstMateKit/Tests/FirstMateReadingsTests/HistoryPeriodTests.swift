import Foundation
import Testing
@testable import FirstMateReadings

struct HistoryPeriodTests {
    /// Midnight there is at 18:15 UTC, which is nobody else's midnight.
    private static let kathmandu = calendar(in: "Asia/Kathmandu")
    private static let beginning = date(10, 16, 10)

    private static func calendar(in timeZone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZone)!
        return calendar
    }

    private static func date(_ day: Int, _ hour: Int, _ minute: Int = 0, _ second: Int = 0) -> Date {
        let parts = DateComponents(year: 2026, month: 3, day: day, hour: hour, minute: minute, second: second)
        return kathmandu.date(from: parts)!
    }

    private func coverage(
        of period: HistoryPeriod,
        from beginning: Date?,
        at now: Date,
        keeping retention: HistoryRetention = .twoDays
    ) -> HistoryCoverage {
        period.coverage(ofReadingsFrom: beginning, at: now, keeping: retention, calendar: Self.kathmandu)
    }

    @Test(arguments: [(date(10, 23, 59, 59), date(10, 0)), (date(11, 0), date(11, 0))])
    func todayStartsAtLatestLocalMidnight(now: Date, expected: Date) {
        #expect(HistoryPeriod.today.start(at: now, keeping: .standard, calendar: Self.kathmandu) == expected)
    }

    @Test func todayIsLongerWhenClocksGoBack() throws {
        let newYork = Self.calendar(in: "America/New_York")
        // The clocks go back that night, so 11 pm is 24 hours after midnight.
        let parts = DateComponents(year: 2026, month: 11, day: 1, hour: 23)
        let evening = try #require(newYork.date(from: parts))
        let start = HistoryPeriod.today.start(at: evening, keeping: .standard, calendar: newYork)
        #expect(evening.timeIntervalSince(start) == 24 * 3600)
    }

    @Test(arguments: [
        (.today, date(10, 23, 59), .since(beginning)),
        (.today, date(11, 0), .today),
        (.lastDay, date(11, 12), .since(beginning)),
        (.lastDay, date(11, 16, 10), .days(1)),
        (.kept, date(11, 16, 10), .since(beginning)),
        (.kept, date(12, 16, 10), .days(2)),
    ] as [(HistoryPeriod, Date, HistoryCoverage)])
    func periodIsNamedOnlyOnceReadingsReachItsStart(period: HistoryPeriod, now: Date, expected: HistoryCoverage) {
        #expect(coverage(of: period, from: Self.beginning, at: now) == expected)
    }

    /// At eleven at night today is read in slots of five minutes.
    @Test(arguments: [
        (date(10, 0, 2, 30), .today),
        (date(10, 0, 6), .since(date(10, 0, 6))),
    ] as [(Date, HistoryCoverage)])
    func todayForgivesNoMoreThanOneSlotAtItsStart(beginning: Date, expected: HistoryCoverage) {
        #expect(coverage(of: .today, from: beginning, at: Self.date(10, 23)) == expected)
    }

    @Test(arguments: [HistoryPeriod.today, .lastDay, .kept])
    func withoutHistoryEveryPeriodStartsAtLaunch(period: HistoryPeriod) {
        #expect(coverage(of: period, from: nil, at: Self.date(10, 12), keeping: .off) == .sinceLaunch)
    }
}
