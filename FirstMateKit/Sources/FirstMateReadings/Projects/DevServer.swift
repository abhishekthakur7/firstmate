public struct DevServer: Sendable, Identifiable {
    /// Programs that no browser can talk to.
    private static let databases: Set = [
        "postgres", "mysqld", "mariadbd", "redis-server", "valkey-server", "mongod", "memcached",
    ]

    /// The listening process and everything it started, except other servers.
    public let processes: [ProcessRecord]
    public let runtime: ServerRuntime?
    /// Lowest first.
    public let ports: [UInt16]
    public let folder: String
    public let command: ServerCommand
    private let main: ProcessRecord

    public var id: ProcessIdentity { main.id }

    public var name: String { command.title(in: runtime) ?? main.name }

    public var kind: String { runtime?.rawValue ?? main.name }

    public var isDatabase: Bool { Self.databases.contains(main.executablePath.fileName) }

    init(_ listening: ListeningProcess, processes: [ProcessRecord]) {
        self.processes = processes
        runtime = ServerRuntime(executablePath: listening.process.executablePath)
        ports = listening.ports.sorted()
        folder = listening.folder
        command = listening.command
        main = listening.process
    }
}
