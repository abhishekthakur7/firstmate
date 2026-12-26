/// Worked out once for each census, because every reading totals its figures by these groups.
struct AppMembers: Sendable {
    struct Group: Sendable {
        let coalition: CoalitionID?
        let processes: [ProcessIdentity]
        /// Whether no other app has a process in the coalition.
        let isWholeCoalition: Bool
    }

    let processes: [ProcessRecord]
    let groups: [Group]
    private let singleProcessCoalitions: Set<CoalitionID>

    init(_ processes: [ProcessRecord], among processesByCoalition: [CoalitionID: [ProcessRecord]]) {
        self.processes = processes
        groups = Dictionary(grouping: processes, by: \.coalition).map { coalition, group in
            Group(
                coalition: coalition,
                processes: group.map(\.id),
                isWholeCoalition: coalition.map { processesByCoalition[$0]?.count == group.count } ?? false
            )
        }
        singleProcessCoalitions = Set(
            groups.filter { $0.isWholeCoalition && $0.processes.count == 1 }.compactMap(\.coalition)
        )
    }

    /// Whether no other process shares the coalition, whose figures are then those of the process.
    func hasOwnCoalition(_ process: ProcessRecord) -> Bool {
        process.coalition.map(singleProcessCoalitions.contains) ?? false
    }
}
