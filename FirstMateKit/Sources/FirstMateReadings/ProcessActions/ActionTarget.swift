public struct ActionTarget: Sendable {
    public enum ID: Hashable, Sendable {
        case app(AppIdentity)
        case process(ProcessIdentity)
        case servers(Set<ProcessIdentity>)
    }

    public let app: AppIdentity
    public let id: ID
    public let processes: [ProcessRecord]
    private let serversName: String?

    public init(app: AppIdentity, processes: [ProcessRecord]) {
        self.app = app
        self.processes = processes
        id = .app(app)
        serversName = nil
    }

    public init(process: ProcessRecord, of app: AppIdentity) {
        self.app = app
        processes = [process]
        id = .process(process.id)
        serversName = nil
    }

    /// - Parameter name: A name for all the servers together, such as that of their project.
    public init(servers: [DevServer], name: String) {
        // A server is treated as a program of its own, not as part of the terminal app it was started from.
        app = .tool(executablePath: servers.first?.processes.first?.executablePath ?? "")
        processes = servers.flatMap(\.processes)
        id = .servers(Set(servers.map(\.id)))
        serversName = name
    }

    public var isWholeApp: Bool { id == .app(app) }
    var isServer: Bool { serversName != nil }

    /// Whether an app's main program is among the processes. Quit asks that program, which can offer to save first,
    /// unless macOS does not run it as an app that can be asked. Then, and without a main program, Quit ends every
    /// process.
    public var hasMainProgram: Bool {
        guard case .application(let bundlePath) = app else { return false }
        return processes.contains { $0.isMainProgram(ofBundle: bundlePath) }
    }

    public var name: String {
        isWholeApp ? app.name : serversName ?? processes.first?.name ?? app.name
    }

    /// The processes may have changed since the user chose the target.
    func current(in census: AppCensus) -> ActionTarget {
        if isWholeApp { return ActionTarget(app: app, processes: census.processes(of: app)) }
        let known = Set(processes.map(\.id))
        return ActionTarget(
            app: app, id: id, processes: census.processes.filter { known.contains($0.id) }, serversName: serversName
        )
    }

    private init(app: AppIdentity, id: ID, processes: [ProcessRecord], serversName: String?) {
        self.app = app
        self.id = id
        self.processes = processes
        self.serversName = serversName
    }

    /// The processes that show the app's windows and respond to its Quit command. Helpers end when they do.
    var frontProcesses: [ProcessRecord] {
        guard isWholeApp else { return processes }
        guard case .application(let bundlePath) = app else { return [] }
        return processes.filter { $0.isMainProgram(ofBundle: bundlePath) }
    }
}
