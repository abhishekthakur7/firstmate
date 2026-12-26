import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct HistoryRangeTests {
    @Test func rangesLongerThanTheRetentionAreUnavailable() {
        func available(_ retention: HistoryRetention) -> [HistoryRange] {
            HistoryRange.allCases.filter { $0.isAvailable(keeping: retention) }
        }
        #expect(available(.off) == [.live])
        #expect(available(.twoDays) == [.live, .twelveHours, .day, .twoDays])
        #expect(available(.week) == HistoryRange.allCases)
    }

    @Test func aRangeIsDrawnOnceATenthOfItIsRecorded() {
        // Two-minute samples: 72 minutes is a tenth of twelve hours.
        func samples(_ count: Int) -> [ReadingSample] {
            Array(repeating: ReadingSample(reading: ReadingID("test"), date: .now, series: [:], figuresByApp: [:]), count: count)
        }
        #expect(!HistoryRange.twelveHours.isWorthDrawing(samples(35)))
        #expect(HistoryRange.twelveHours.isWorthDrawing(samples(36)))
        #expect(HistoryRange.live.isWorthDrawing([]))
    }
}
