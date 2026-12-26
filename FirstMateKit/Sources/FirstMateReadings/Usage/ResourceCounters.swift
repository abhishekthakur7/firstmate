public struct ResourceCounters: Sendable {
    /// Only the current user's processes.
    public let processes: [ProcessIdentity: ProcessCounters]
    /// Empty when macOS does not provide them.
    public let coalitions: [CoalitionID: CoalitionCounters]

    public init(processes: [ProcessIdentity: ProcessCounters], coalitions: [CoalitionID: CoalitionCounters]) {
        self.processes = processes
        self.coalitions = coalitions
    }

    public func coalitionTotals<Total>(
        _ total: (CoalitionCounters) -> Total
    ) -> [CoalitionID: CoalitionTotal<Total>] {
        coalitions.mapValues { CoalitionTotal(total($0), activeTime: $0.activeTime) }
    }
}
