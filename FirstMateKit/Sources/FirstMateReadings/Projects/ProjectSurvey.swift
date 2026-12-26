public struct ProjectSurvey {
    /// macOS assigns ports from here up to programs that do not ask for a particular one.
    private static let firstEphemeralPort: UInt16 = 49152

    private let folders: ProjectFolders

    public init(home: String, exists: @escaping (_ path: String) -> Bool) {
        folders = ProjectFolders(home: home, exists: exists)
    }

    /// Rules out macOS and ordinary apps by path alone, before their ports and folders are looked up.
    public static func mayBeServer(_ process: ProcessRecord) -> Bool {
        let path = process.executablePath
        return switch process.standaloneOwner {
        // The Python installer puts the interpreter in a small app inside its framework.
        case .application: path.hasSuffix("/Python.app/Contents/MacOS/Python")
        // Of the programs that come with macOS, only language runtimes can run a development server.
        case .macOS: path.hasPrefix("/usr/bin/") && ServerRuntime(executablePath: path) != nil
        case .tool: true
        }
    }

    public func projects(of listening: [ListeningProcess], among processes: [ProcessRecord]) -> [Project] {
        let accepted = listening.filter(isDevServer)
        let servers = servers(from: accepted, among: processes)
        return Dictionary(grouping: servers) { folders.root(of: $0.folder) ?? $0.folder }
            .map { folder, servers in Project(folder: folder, servers: servers.sorted { $0.id < $1.id }) }
            .sorted { ($0.name.lowercased(), $0.folder) < ($1.name.lowercased(), $1.folder) }
    }

    /// A server listens on at least one port that somebody chose. Tools that only open a private channel, for
    /// example to an editor, take whichever port macOS assigns. A language runtime counts in any folder that
    /// may hold a project; other programs, such as databases, only when they run inside one.
    private func isDevServer(_ listening: ListeningProcess) -> Bool {
        guard
            !Self.chosen(listening.ports).isEmpty,
            Self.mayBeServer(listening.process),
            folders.mayHoldProject(listening.folder)
        else { return false }
        return ServerRuntime(executablePath: listening.process.executablePath) != nil
            || folders.root(of: listening.folder) != nil
    }

    private static func chosen(_ ports: Set<UInt16>) -> Set<UInt16> {
        ports.filter { $0 < firstEphemeralPort }
    }

    private func servers(from listening: [ListeningProcess], among processes: [ProcessRecord]) -> [DevServer] {
        let children = Dictionary(grouping: processes, by: \.parent)
        let serversByPID = Dictionary(listening.map { ($0.process.id.pid, $0) }, uniquingKeysWith: { $1 })
        let parents = processes.byPID.mapValues(\.parent)

        // Workers listen on a port that their server opened.
        func isWorker(_ candidate: ListeningProcess) -> Bool {
            var seen: Set<Int32> = [candidate.process.id.pid]
            var ancestor = parents[candidate.process.id.pid]
            while let pid = ancestor, seen.insert(pid).inserted {
                if let server = serversByPID[pid], Self.chosen(candidate.ports).isSubset(of: server.ports) { return true }
                ancestor = parents[pid]
            }
            return false
        }

        let mains = listening.filter { !isWorker($0) }
        let mainPIDs = Set(mains.map(\.process.id.pid))
        return mains.map { main in
            var members = [main.process]
            var next = 0
            while next < members.count {
                members += children[members[next].id.pid, default: []].filter { !mainPIDs.contains($0.id.pid) }
                next += 1
            }
            return DevServer(main, processes: members)
        }
    }
}

extension ProcessIdentity {
    fileprivate static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.startedAt, lhs.pid) < (rhs.startedAt, rhs.pid)
    }
}
