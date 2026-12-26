import Foundation

public struct CPUFigures: Summable {
    /// Percent of one core, so an app using several cores exceeds 100.
    public let percent: Double
    public let time: TimeInterval
    /// `nil` when macOS hides the threads of any process involved.
    public let threads: Int?

    public init(percent: Double, time: TimeInterval, threads: Int?) {
        self.percent = percent
        self.time = time
        self.threads = threads
    }

    public static let zero = CPUFigures(percent: 0, time: 0, threads: 0)

    public static func + (lhs: Self, rhs: Self) -> Self {
        CPUFigures(
            percent: lhs.percent + rhs.percent,
            time: lhs.time + rhs.time,
            threads: lhs.threads.flatMap { count in rhs.threads.map { count + $0 } }
        )
    }
}
