import Foundation

/// Cumulative CPU time, as the kernel counts it.
public struct CPUCounters: Sendable {
    public struct Process: Sendable {
        public let time: TimeInterval
        public let endedChildrenTime: TimeInterval
        public let threads: Int

        public init(time: TimeInterval, endedChildrenTime: TimeInterval, threads: Int) {
            self.time = time
            self.endedChildrenTime = endedChildrenTime
            self.threads = threads
        }
    }

    /// Only the current user's processes.
    public let processes: [ProcessIdentity: Process]
    /// Empty when macOS does not provide them.
    public let coalitions: [CoalitionID: CoalitionTotal<TimeInterval>]

    public init(processes: [ProcessIdentity: Process], coalitions: [CoalitionID: CoalitionTotal<TimeInterval>]) {
        self.processes = processes
        self.coalitions = coalitions
    }
}
