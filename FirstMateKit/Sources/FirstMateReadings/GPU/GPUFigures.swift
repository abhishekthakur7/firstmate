public struct GPUFigures: Summable {
    /// Percent of elapsed time the app's work was running. Work can overlap, so apps may add up to more than
    /// the chip's load.
    public let percent: Double
    /// Percent of one core. `nil` when macOS shares it only with the process's owner.
    public let cpuPercent: Double?

    public init(percent: Double, cpuPercent: Double?) {
        self.percent = percent
        self.cpuPercent = cpuPercent
    }

    public static let zero = GPUFigures(percent: 0, cpuPercent: 0)

    public static func + (lhs: Self, rhs: Self) -> Self {
        GPUFigures(
            percent: lhs.percent + rhs.percent,
            cpuPercent: lhs.cpuPercent.flatMap { percent in rhs.cpuPercent.map { percent + $0 } }
        )
    }
}
