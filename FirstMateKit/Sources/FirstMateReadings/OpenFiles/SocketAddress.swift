public struct SocketAddress: Hashable, Sendable, CustomStringConvertible {
    /// `nil` for every address the Mac has.
    public let host: String?
    public let port: UInt16

    public init(host: String?, port: UInt16) {
        self.host = host
        self.port = port
    }

    public var isOnThisMac: Bool { host == "::1" || host?.hasPrefix("127.") == true }

    public var description: String {
        guard let host else { return "*:\(port)" }
        return host.contains(":") ? "[\(host)]:\(port)" : "\(host):\(port)"
    }
}
