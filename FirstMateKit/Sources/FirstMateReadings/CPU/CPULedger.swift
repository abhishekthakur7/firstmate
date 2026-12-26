import Foundation

/// A build starts hundreds of processes that begin and end between two observations. Their time shows up
/// in the `endedChildrenTime` of the process that launched them, so it is counted there.
public struct CPULedger: Sendable {
    private struct Observation {
        let census: AppCensus
        let counters: CPUCounters
    }

    private var ledger = UsageLedger<CPUTotal>()
    private var previous: Observation?
    /// Time already counted for processes that have since ended, by the ancestor whose `endedChildrenTime`
    /// now includes it.
    private var alreadyCounted: [ProcessIdentity: TimeInterval] = [:]

    public init() {}

    /// Returns `nil` for the first observation, which has nothing to compare with.
    public mutating func usage(of counters: CPUCounters, in census: AppCensus) -> [AppUsage<CPUFigures>]? {
        if let previous {
            alreadyCounted.merge(Self.timeHandedToAncestors(from: previous, to: counters), uniquingKeysWith: +)
            alreadyCounted = alreadyCounted.filter { counters.processes[$0.key] != nil }
        }
        previous = Observation(census: census, counters: counters)

        var processes: [ProcessIdentity: CPUTotal] = [:]
        for (id, counter) in counters.processes {
            processes[id] = CPUTotal(
                time: counter.time,
                endedChildrenTime: counter.endedChildrenTime - alreadyCounted[id, default: 0],
                threads: counter.threads
            )
        }
        var coalitions: [CoalitionID: CoalitionTotal<CPUTotal>] = [:]
        for (id, coalition) in counters.coalitions {
            let threads = census.processesByCoalition[id, default: []].map { counters.processes[$0.id]?.threads }
            coalitions[id] = CoalitionTotal(
                CPUTotal(
                    time: coalition.total,
                    endedChildrenTime: 0,
                    threads: threads.contains(nil) ? nil : threads.compactMap(\.self).reduce(0, +)
                ),
                activeTime: coalition.activeTime
            )
        }
        return ledger.usage(processes: processes, coalitions: coalitions, in: census)
    }

    private static func timeHandedToAncestors(
        from earlier: Observation,
        to later: CPUCounters
    ) -> [ProcessIdentity: TimeInterval] {
        let earlierProcesses = earlier.census.processes.byPID
        var handedOver: [ProcessIdentity: TimeInterval] = [:]
        for process in earlier.census.processes where later.processes[process.id] == nil {
            guard let counter = earlier.counters.processes[process.id] else { continue }
            var ancestor = earlierProcesses[process.parent]
            while let candidate = ancestor, later.processes[candidate.id] == nil, candidate.id.pid > 1 {
                ancestor = earlierProcesses[candidate.parent]
            }
            if let ancestor { handedOver[ancestor.id, default: 0] += counter.time + counter.endedChildrenTime }
        }
        return handedOver
    }
}
