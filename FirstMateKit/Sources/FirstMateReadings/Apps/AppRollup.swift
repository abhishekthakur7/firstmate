struct AppRollup {
    private let processes: [Int32: ProcessRecord]
    /// The first process of each coalition, which is the one macOS launched.
    private let leads: [CoalitionID: ProcessRecord]
    private var owners: [Int32: AppIdentity] = [:]

    init(_ processes: [ProcessRecord]) {
        self.processes = processes.byPID
        leads = Dictionary(
            processes.compactMap { process in process.coalition.map { ($0, process) } },
            uniquingKeysWith: { ($0.id.startedAt, $0.id.pid) <= ($1.id.startedAt, $1.id.pid) ? $0 : $1 }
        )
    }

    mutating func owner(of process: ProcessRecord) -> AppIdentity {
        let pid = process.id.pid
        if let known = owners[pid] { return known }
        let standalone = process.standaloneOwner
        // Set before following other processes, so that a loop between them ends here.
        owners[pid] = standalone
        let owner = inheritedOwner(of: process, standalone: standalone) ?? standalone
        owners[pid] = owner
        return owner
    }

    private mutating func inheritedOwner(of process: ProcessRecord, standalone: AppIdentity) -> AppIdentity? {
        // A later start means the responsible process has ended and its number was reused.
        if let responsible = another(process.responsible, than: process),
           responsible.id.startedAt <= process.id.startedAt {
            return owner(of: responsible)
        }
        if case .application = standalone { return nil }
        if let lead = process.coalition.flatMap({ leads[$0] }), lead.id != process.id { return owner(of: lead) }
        if let parent = another(process.parent, than: process) { return owner(of: parent) }
        return nil
    }

    private func another(_ pid: Int32?, than process: ProcessRecord) -> ProcessRecord? {
        let launchd: Int32 = 1
        guard let pid, pid > launchd, pid != process.id.pid else { return nil }
        return processes[pid]
    }
}
