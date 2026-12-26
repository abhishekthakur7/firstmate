public struct EnergyFigures: Summable {
    public let watts: Double
    /// Percent of one core.
    public let cpuPercent: Double

    public init(watts: Double, cpuPercent: Double) {
        self.watts = watts
        self.cpuPercent = cpuPercent
    }

    public static let zero = EnergyFigures(watts: 0, cpuPercent: 0)

    public static func + (lhs: Self, rhs: Self) -> Self {
        EnergyFigures(watts: lhs.watts + rhs.watts, cpuPercent: lhs.cpuPercent + rhs.cpuPercent)
    }
}
