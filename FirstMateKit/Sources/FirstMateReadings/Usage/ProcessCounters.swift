import Foundation

/// What macOS has counted for one process since it started. The thread count and memory are current values.
public struct ProcessCounters: Sendable {
    public let cpuTime: TimeInterval
    public let endedChildrenTime: TimeInterval
    public let threads: Int?
    /// Covers the processor only. macOS counts GPU energy for coalitions but not for processes.
    public let cpuJoules: Double
    /// In bytes.
    public let footprint: UInt64
    /// In bytes.
    public let neuralEngineMemory: Int64
    public let disk: DiskBytes

    public init(
        cpuTime: TimeInterval,
        endedChildrenTime: TimeInterval,
        threads: Int?,
        cpuJoules: Double,
        footprint: UInt64,
        neuralEngineMemory: Int64,
        disk: DiskBytes
    ) {
        self.cpuTime = cpuTime
        self.endedChildrenTime = endedChildrenTime
        self.threads = threads
        self.cpuJoules = cpuJoules
        self.footprint = footprint
        self.neuralEngineMemory = neuralEngineMemory
        self.disk = disk
    }
}
