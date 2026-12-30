import Foundation

public struct AppCensus: Sendable {
    public let date: Date
    /// For the time between two censuses, which a change of the Mac's clock would distort in `date`.
    let instant: ContinuousClock.Instant
    /// In the order they started, so that equal ones keep their places from one census to the next.
    public let processes: [ProcessRecord]
    public let processesByCoalition: [CoalitionID: [ProcessRecord]]
    private let apps: [AppIdentity: AppMembers]

    public init(date: Date, instant: ContinuousClock.Instant = .now, processes: [ProcessRecord]) {
        self.date = date
        self.instant = instant
        let processes = processes.sorted { ($0.id.startedAt, $0.id.pid) < ($1.id.startedAt, $1.id.pid) }
        self.processes = processes
        let processesByCoalition = processes.reduce(into: [CoalitionID: [ProcessRecord]]()) { groups, process in
            if let coalition = process.coalition { groups[coalition, default: []].append(process) }
        }
        self.processesByCoalition = processesByCoalition
        var rollup = AppRollup(processes)
        apps = Dictionary(grouping: processes) { rollup.owner(of: $0) }
            .mapValues { AppMembers($0, among: processesByCoalition) }
    }

    public func processes(of app: AppIdentity) -> [ProcessRecord] {
        apps[app]?.processes ?? []
    }

    func apps(owning processes: Set<ProcessIdentity>) -> [AppIdentity] {
        apps.filter { $0.value.processes.contains { processes.contains($0.id) } }.map(\.key)
    }

    /// A coalition's figures cover every process, including those of other users and those that have ended, so
    /// they are preferred. When several apps share a coalition its figures cannot be split, and the figures of
    /// each app's processes are added up instead.
    ///
    /// - Parameter processesAreEstimates: Whether the figures for single processes are only approximate. Totals
    ///   that rest on them are then marked as estimates.
    public func usage<Figures: Summable>(
        processes figures: [ProcessIdentity: Figures],
        coalitions: [CoalitionID: Figures],
        missing reason: UnavailableReason = .ownedByAnotherUser,
        processesAreEstimates: Bool = false
    ) -> [AppUsage<Figures>] {
        apps.map { app, members in
            var parts: [Figures] = []
            var isExact = true
            for group in members.groups {
                if group.isWholeCoalition, let whole = group.coalition.flatMap({ coalitions[$0] }) {
                    parts.append(whole)
                } else {
                    let known = group.processes.compactMap { figures[$0] }
                    parts += known
                    isExact = isExact && known.count == group.processes.count && !processesAreEstimates
                }
            }
            let sum = parts.reduce(.zero, +)
            return AppUsage(
                app: app,
                processes: members.processes.map { process in
                    let own = figures[process.id]
                    let whole = members.hasOwnCoalition(process) ? process.coalition.flatMap { coalitions[$0] } : nil
                    let value: MeasuredValue<Figures> = if let own, !processesAreEstimates {
                        .measured(own)
                    } else if let whole {
                        .measured(whole)
                    } else if let own {
                        .estimated(own)
                    } else {
                        .unavailable(reason)
                    }
                    return ProcessUsage(process: process, figures: value)
                },
                total: parts.isEmpty ? .unavailable(reason) : isExact ? .measured(sum) : .estimated(sum)
            )
        }
    }
}
