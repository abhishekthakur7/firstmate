import Foundation
import Testing
@testable import FirstMateDesign

@MainActor
struct UnbrokenRunsTests {
    @Test func changeOfReadingRateDoesNotBreak() {
        #expect(runLengths(intervals: [1, 1, 1, 1, 1, 5, 5]) == [8])
    }

    @Test(arguments: [2, 300] as [TimeInterval])
    func pauseBreaks(usual: TimeInterval) {
        #expect(runLengths(intervals: [usual, usual, 3600, usual, usual]) == [3, 3])
    }

    @Test func pausesInRowAllBreak() {
        #expect(runLengths(intervals: [2, 2, 2, 2, 900, 900, 900, 2, 2, 2, 2]) == [5, 1, 1, 5])
    }

    private func runLengths(intervals: [TimeInterval]) -> [Int] {
        var age = intervals.reduce(0, +), points = [TimelineChart.Point(age: age, value: 0)]
        for interval in intervals {
            age -= interval
            points.append(TimelineChart.Point(age: age, value: 0))
        }
        return points.unbrokenRuns.map(\.count)
    }
}
