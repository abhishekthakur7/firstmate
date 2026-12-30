import Foundation

extension [TimelineChart.Point] {
    /// The point closest to `age`, or nil if it is further away than `distance`, as happens for times when the Mac
    /// was asleep. The points are ordered oldest first.
    func nearest(to age: TimeInterval, within distance: TimeInterval) -> TimelineChart.Point? {
        var start = startIndex, end = endIndex
        while start < end {
            let middle = start + (end - start) / 2
            if self[middle].age > age { start = middle + 1 } else { end = middle }
        }
        return self[Swift.max(start - 1, startIndex)..<Swift.min(start + 1, endIndex)]
            .min { abs($0.age - age) < abs($1.age - age) }
            .flatMap { abs($0.age - age) <= distance ? $0 : nil }
    }
}
