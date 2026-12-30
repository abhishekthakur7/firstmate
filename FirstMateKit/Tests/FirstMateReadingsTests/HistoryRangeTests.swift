import Foundation
import Testing
@testable import FirstMateReadings

struct HistoryRangeTests {
    @Test(arguments: [
        (.off, [.live]),
        (.twoDays, [.live, .twelveHours, .day, .twoDays]),
        (.threeDays, [.live, .twelveHours, .day, .twoDays, .threeDays]),
        (.week, HistoryRange.allCases),
    ] as [(HistoryRetention, [HistoryRange])])
    func rangesLongerThanRetentionAreUnavailable(retention: HistoryRetention, expected: [HistoryRange]) {
        #expect(HistoryRange.allCases.filter { $0.isAvailable(keeping: retention) } == expected)
    }

    /// Two-minute samples: 72 minutes is a tenth of twelve hours.
    @Test(arguments: [
        (.twelveHours, 35, false), (.twelveHours, 36, true), (.live, 0, true),
    ] as [(HistoryRange, Int, Bool)])
    func rangeIsDrawnOnceATenthOfItIsRecorded(range: HistoryRange, sampleCount: Int, expected: Bool) {
        let sample = ReadingSample(reading: ReadingID("test"), date: .now, series: [:], figuresByApp: [:])
        #expect(range.isWorthDrawing(Array(repeating: sample, count: sampleCount)) == expected)
    }
}
