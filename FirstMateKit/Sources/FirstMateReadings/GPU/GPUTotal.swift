import Foundation

public struct GPUTotal: RunningTotal {
    public let gpuTime: TimeInterval
    public let cpuTime: TimeInterval?

    public init(gpuTime: TimeInterval, cpuTime: TimeInterval?) {
        self.gpuTime = gpuTime
        self.cpuTime = cpuTime
    }

    public static let zero = GPUTotal(gpuTime: 0, cpuTime: 0)

    public func figures(since earlier: Self, over seconds: TimeInterval) -> GPUFigures? {
        guard gpuTime >= earlier.gpuTime else { return nil }
        let cpu = cpuTime.flatMap { time in earlier.cpuTime.map { max(0, time - $0) } }
        return GPUFigures(
            percent: (gpuTime - earlier.gpuTime) / seconds * 100,
            cpuPercent: cpu.map { $0 / seconds * 100 }
        )
    }
}
