import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateInterface

struct ChartFocusTests {
    private static let now = Date(timeIntervalSinceReferenceDate: 0)
    private static let hour: TimeInterval = 3600

    @Test(arguments: await [
        (240, .live), (241, .twelveHours), (13 * hour, .day), (30 * 24 * hour, .week),
    ] as [(TimeInterval, HistoryRange)])
    func momentIsShownAtNarrowestRangeThatReachesIt(age: TimeInterval, expected: HistoryRange) {
        var focus = ChartFocus(range: .twoDays)
        focus.turn(to: .macOS, at: Self.now - age, since: nil, now: Self.now)
        #expect(focus == ChartFocus(range: expected, app: .macOS, moment: Self.now - age))
    }

    @Test func appWithoutMomentKeepsRange() {
        var focus = ChartFocus(range: .day, moment: Self.now)
        focus.turn(to: .macOS, at: nil, since: nil, now: Self.now)
        #expect(focus == ChartFocus(range: .day, app: .macOS))
    }

    @Test(arguments: [
        (.live, 6, .twelveHours), (.week, 6, .twelveHours), (.week, 0, .live),
    ] as [(HistoryRange, TimeInterval, HistoryRange)])
    func figuresSinceATimeAreShownAtNarrowestRangeThatIncludesIt(
        range: HistoryRange, hoursAgo: TimeInterval, expected: HistoryRange
    ) {
        var focus = ChartFocus(range: range)
        focus.turn(to: .macOS, at: nil, since: Self.now - hoursAgo * Self.hour, now: Self.now)
        #expect(focus == ChartFocus(range: expected, app: .macOS))
    }

    @Test(arguments: [(.twelveHours, false), (.twoDays, true)] as [(HistoryRange, Bool)])
    func choosingRangeKeepsOnlyMomentItReaches(range: HistoryRange, keepsMoment: Bool) {
        let moment = Self.now - 13 * Self.hour
        var focus = ChartFocus(range: .day, app: .macOS, moment: moment)
        focus.choose(range, now: Self.now)
        #expect(focus == ChartFocus(range: range, app: .macOS, moment: keepsMoment ? moment : nil))
    }
}
