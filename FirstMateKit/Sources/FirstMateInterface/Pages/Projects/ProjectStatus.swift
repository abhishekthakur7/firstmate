import FirstMateReadings

struct ProjectStatus: Identifiable {
    let project: Project
    let servers: [ServerStatus]

    var id: String { project.id }
    var processor: MeasuredValue<CPUFigures> { .total(of: servers.map(\.processor)) }
    var memory: MeasuredValue<MemoryFigures> { .total(of: servers.map(\.memory)) }

    /// Nil while the activity of some is unknown and none is working.
    var isIdle: Bool? {
        if servers.contains(where: { $0.activity == .working }) { return false }
        return servers.allSatisfy(\.isIdle) ? true : nil
    }
}
