import Foundation

extension [TimelineChart.Point] {
    /// Split wherever two points are further apart than `distance`. Nil goes by the usual distance between them.
    func runs(joinedWithin distance: TimeInterval?) -> [ArraySlice<TimelineChart.Point>] {
        guard let distance else { return unbrokenRuns }
        var runs: [ArraySlice<TimelineChart.Point>] = []
        var start = startIndex
        for index in indices.dropLast() where self[index].age - self[index + 1].age > distance {
            runs.append(self[start...index])
            start = index + 1
        }
        return runs + [self[start...]]
    }
}
