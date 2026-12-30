import Foundation

/// Turns running totals into figures for each app by comparing them with those of the previous observation.
public struct UsageLedger<Total: RunningTotal>: Sendable {
    private struct Observation {
        let date: Date
        let instant: ContinuousClock.Instant
        let processes: [ProcessIdentity: Total]
        let coalitions: [CoalitionID: CoalitionTotal<Total>]
    }

    private var previous: Observation?

    public init() {}

    /// Returns `nil` for the first observation, which has nothing to compare with.
    public mutating func usage(
        processes: [ProcessIdentity: Total],
        coalitions: [CoalitionID: CoalitionTotal<Total>],
        in census: AppCensus,
        processesAreEstimates: Bool = false
    ) -> [AppUsage<Total.Figures>]? {
        defer {
            previous = Observation(
                date: census.date,
                instant: census.instant,
                processes: processes,
                coalitions: coalitions
            )
        }
        guard let previous, census.instant > previous.instant else { return nil }
        let elapsed = (census.instant - previous.instant) / .seconds(1)
        // Totals are read a moment after the processes were listed.
        let readingDelay: TimeInterval = 1

        var processFigures: [ProcessIdentity: Total.Figures] = [:]
        processFigures.reserveCapacity(processes.count)
        for (id, total) in processes {
            let isNew = id.startedAt >= previous.date
            guard let baseline = previous.processes[id] ?? (isNew ? .zero : nil) else { continue }
            processFigures[id] = total.figures(since: baseline, over: elapsed)
        }
        var coalitionFigures: [CoalitionID: Total.Figures] = [:]
        coalitionFigures.reserveCapacity(coalitions.count)
        for (id, coalition) in coalitions {
            // A service that macOS restarts returns to its old coalition, whose total includes earlier runs.
            // Only a coalition with no activity from before the previous observation counts from zero.
            let isNew = coalition.activeTime <= elapsed + readingDelay
            guard let baseline = previous.coalitions[id]?.total ?? (isNew ? .zero : nil) else { continue }
            coalitionFigures[id] = coalition.total.figures(since: baseline, over: elapsed)
        }
        return census.usage(
            processes: processFigures,
            coalitions: coalitionFigures,
            processesAreEstimates: processesAreEstimates
        )
    }
}
