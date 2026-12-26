import Foundation

/// What macOS has counted for one coalition since it was created. Only `footprint` is a current value.
public struct CoalitionCounters: Sendable {
    /// How long the coalition has had a process running.
    public let activeTime: TimeInterval
    public let cpuTime: TimeInterval
    public let gpuTime: TimeInterval
    /// Covers the processor and the GPU.
    public let joules: Double
    /// In bytes. `nil` on versions of macOS that do not report it.
    public let footprint: UInt64?
    public let disk: DiskBytes

    public init(
        activeTime: TimeInterval,
        cpuTime: TimeInterval,
        gpuTime: TimeInterval,
        joules: Double,
        footprint: UInt64?,
        disk: DiskBytes
    ) {
        self.activeTime = activeTime
        self.cpuTime = cpuTime
        self.gpuTime = gpuTime
        self.joules = joules
        self.footprint = footprint
        self.disk = disk
    }
}
