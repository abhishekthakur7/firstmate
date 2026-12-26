public struct ListeningProcess: Sendable {
    public let process: ProcessRecord
    public let ports: Set<UInt16>
    /// The current working directory, which can differ from the one it was started in.
    public let folder: String
    public let command: ServerCommand

    public init(process: ProcessRecord, ports: Set<UInt16>, folder: String, command: ServerCommand) {
        self.process = process
        self.ports = ports
        self.folder = folder
        self.command = command
    }
}
