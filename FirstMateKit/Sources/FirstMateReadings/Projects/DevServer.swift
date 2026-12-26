public struct DevServer: Sendable, Identifiable {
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

    init(_ listening: ListeningProcess, processes: [ProcessRecord]) {
        self.processes = processes
        runtime = ServerRuntime(executablePath: listening.process.executablePath)
        ports = listening.ports.sorted()
        folder = listening.folder
        command = listening.command
        main = listening.process
    }
}
