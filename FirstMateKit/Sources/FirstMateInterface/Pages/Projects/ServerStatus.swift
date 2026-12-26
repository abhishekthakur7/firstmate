import FirstMateReadings

struct ServerStatus: Identifiable {
    let server: DevServer
    let projectName: String
    /// Relative to the project folder. Nil for a server that works at its top.
    let subfolder: String?
    let processor: MeasuredValue<CPUFigures>
    let memory: MeasuredValue<MemoryFigures>
    /// Nil while it is too early to tell.
    let activity: ServerActivity?

    var id: ProcessIdentity { server.id }

    var isIdle: Bool { if case .idle = activity { true } else { false } }
}
