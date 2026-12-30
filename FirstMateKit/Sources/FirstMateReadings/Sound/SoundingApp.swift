public struct SoundingApp: Hashable, Sendable, Identifiable {
    public let app: AppIdentity
    public let clients: [AudioClient]

    public var id: AppIdentity { app }
    public var isPlaying: Bool { clients.contains(where: \.isPlaying) }
    var output: String? { clients.first { $0.isPlaying && $0.output != nil }?.output }

    public init(app: AppIdentity, clients: [AudioClient]) {
        self.app = app
        self.clients = clients
    }

    /// Groups clients by the app that owns them. macOS itself is left out, because its sounds, such as calls
    /// and alerts, follow the system volume.
    public static func fold(_ clients: [AudioClient], processes: [ProcessRecord]) -> [SoundingApp] {
        var rollup = AppRollup(processes)
        let records = processes.byPID
        let owned = clients.sorted { $0.pid < $1.pid }.compactMap { client in
            records[client.pid].map { (app: rollup.owner(of: $0), client: client) }
        }
        return Dictionary(grouping: owned, by: \.app)
            .filter { $0.key != .macOS }
            .map { SoundingApp(app: $0.key, clients: $0.value.map(\.client)) }
            .sorted { first, second in
                let order = first.app.name.localizedStandardCompare(second.app.name)
                return order == .orderedSame ? first.app.path < second.app.path : order == .orderedAscending
            }
    }
}
