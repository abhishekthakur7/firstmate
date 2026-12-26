import FirstMateReadings

struct StopRequest {
    enum Scope {
        case server
        case project(String)
        case idle
    }

    let scope: Scope
    let servers: [ServerStatus]

    /// Idle servers are unrelated to each other, so each is stopped and reported on its own.
    var targets: [ActionTarget] {
        switch scope {
        case .project(let name): [ActionTarget(servers: servers.map(\.server), name: name)]
        case .server, .idle: servers.map { ActionTarget(servers: [$0.server], name: $0.server.name) }
        }
    }
}
