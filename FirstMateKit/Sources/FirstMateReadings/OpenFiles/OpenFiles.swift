/// What one process has open.
public struct OpenFiles: Sendable {
    public struct SocketGroup: Equatable, Sendable {
        public let socket: NetworkSocket
        public let count: Int
    }

    /// Each path once, however often it is open.
    public let paths: [String]
    public let sockets: [SocketGroup]
    /// Pipes, queues, local sockets and whatever else has neither a path nor a port.
    public let otherCount: Int

    public init(paths: [String], sockets: [NetworkSocket], otherCount: Int) {
        self.paths = Set(paths).sorted()
        self.sockets = Dictionary(grouping: sockets, by: \.self)
            .map { SocketGroup(socket: $0, count: $1.count) }
            .sorted { $0.socket.rank < $1.socket.rank }
        self.otherCount = otherCount
    }

    public var socketCount: Int { sockets.reduce(0) { $0 + $1.count } }
}
