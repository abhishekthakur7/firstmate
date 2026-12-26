import Foundation

extension [ReadingSample] {
    /// The sample closest to `date`, or `nil` if it is further away than `distance`, as happens for times
    /// when the Mac was asleep.
    public func nearest(to date: Date, within distance: TimeInterval) -> ReadingSample? {
        func gap(_ sample: ReadingSample) -> TimeInterval { abs(sample.date.timeIntervalSince(date)) }
        return self.min { gap($0) < gap($1) }.flatMap { gap($0) <= distance ? $0 : nil }
    }
}
