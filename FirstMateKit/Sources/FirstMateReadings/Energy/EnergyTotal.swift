import Foundation

public struct EnergyTotal: RunningTotal {
    public let joules: Double
    public let cpuTime: TimeInterval

    public init(joules: Double, cpuTime: TimeInterval) {
        self.joules = joules
        self.cpuTime = cpuTime
    }

    public static let zero = EnergyTotal(joules: 0, cpuTime: 0)

    public func figures(since earlier: Self, over seconds: TimeInterval) -> EnergyFigures? {
        guard joules >= earlier.joules, cpuTime >= earlier.cpuTime else { return nil }
        return EnergyFigures(
            watts: (joules - earlier.joules) / seconds,
            cpuPercent: (cpuTime - earlier.cpuTime) / seconds * 100
        )
    }
}
