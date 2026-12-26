import Foundation

public struct ProcessTraffic: Sendable {
    /// Counters start from zero with each observer, so they can be compared only within the same one.
    public let observer: Int
    public let date: Date
    /// Keyed by process number. Includes processes that ended a moment ago, and leaves out those that have
    /// moved nothing.
    public let counters: [Int32: NetworkBytes]

    public init(observer: Int, date: Date, counters: [Int32: NetworkBytes]) {
        self.observer = observer
        self.date = date
        self.counters = counters
    }
}
