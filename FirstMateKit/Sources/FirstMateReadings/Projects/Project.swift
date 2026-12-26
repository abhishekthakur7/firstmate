public struct Project: Sendable, Identifiable {
    public let folder: String
    /// In the order they were started.
    public let servers: [DevServer]

    public var id: String { folder }

    public var name: String { folder.fileName }

    /// The server's folder relative to the project's. `nil` for a server that runs in the project's own folder.
    public func subfolder(of server: DevServer) -> String? {
        server.folder.hasPrefix(folder + "/") ? String(server.folder.dropFirst(folder.count + 1)) : nil
    }
}
