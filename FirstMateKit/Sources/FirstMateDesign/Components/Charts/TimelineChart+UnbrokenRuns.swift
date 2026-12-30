import Foundation

extension [TimelineChart.Point] {
    /// Split at every pause well beyond the usual distance between points, such as while the Mac slept.
    /// Joining across it would claim values that nobody measured.
    var unbrokenRuns: [ArraySlice<TimelineChart.Point>] {
        let intervals = zip(self, dropFirst()).map { $0.age - $1.age }
        guard !intervals.isEmpty else { return [self[...]] }
        // The user may change the rate of live readings halfway through the chart, and the usual distance is then too
        // short for the slower part. 15 s is three times the slowest rate on offer.
        let longestUnbroken = Swift.max(intervals.sorted()[(intervals.count - 1) / 2] * 3, 15)
        var runs: [ArraySlice<TimelineChart.Point>] = []
        var start = 0
        for (index, interval) in intervals.enumerated() where interval > longestUnbroken {
            runs.append(self[start...index])
            start = index + 1
        }
        return runs + [self[start...]]
    }
}
