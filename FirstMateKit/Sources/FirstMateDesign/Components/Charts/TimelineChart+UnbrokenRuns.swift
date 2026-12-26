import Foundation

extension [TimelineChart.Point] {
    /// Split at every pause well beyond the usual distance between points, such as while the Mac slept.
    /// Joining across it would claim values that nobody measured.
    var unbrokenRuns: [ArraySlice<TimelineChart.Point>] {
        let intervals = zip(self, dropFirst()).map { $0.age - $1.age }
        guard !intervals.isEmpty else { return [self[...]] }
        let longestUnbroken = intervals.sorted()[intervals.count / 2] * 3
        var runs: [ArraySlice<TimelineChart.Point>] = []
        var start = 0
        for (index, interval) in intervals.enumerated() where interval > longestUnbroken {
            runs.append(self[start...index])
            start = index + 1
        }
        return runs + [self[start...]]
    }
}
