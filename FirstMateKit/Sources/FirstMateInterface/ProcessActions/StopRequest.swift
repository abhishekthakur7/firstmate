import FirstMateReadings

struct StopRequest {
    enum Scope {
        case server
        case project(String)
        /// - Parameter isStillIdle: Asked for as long as the dialog is open, because a server may start working again.
        case idle(isStillIdle: (DevServer) -> Bool)
    }

    let scope: Scope
    private let requested: [ServerStatus]

    init(scope: Scope, servers: [ServerStatus]) {
        self.scope = scope
        requested = servers
    }

    /// Those that confirming would stop now.
    var servers: [ServerStatus] {
        if case .idle(let isStillIdle) = scope { requested.filter { isStillIdle($0.server) } } else { requested }
    }

    /// Idle servers are unrelated to each other, so each is stopped and reported on its own.
    var targets: [ActionTarget] {
        switch scope {
        case .project(let name) where servers.count > 1: [ActionTarget(servers: servers.map(\.server), name: name)]
        // Servers of different projects often share a name.
        case .server, .project, .idle:
            servers.map { ActionTarget(servers: [$0.server], name: "\($0.server.name) in \($0.projectName)") }
        }
    }
}
