import FirstMateMonitoring
import FirstMateReadings
import Foundation
import Observation

/// Joins the development servers with their share of the CPU and memory readings, and tracks which of
/// them are idle.
@Observable
public final class ProjectBoard {
    private let discovery: LiveReading<ProjectReading>
    private let processor: LiveReading<CPUReading>
    private let memory: LiveReading<MemoryReading>
    private var activityWatch = ServerActivityWatch()

    public init(
        _ discovery: LiveReading<ProjectReading>,
        processor: LiveReading<CPUReading>,
        memory: LiveReading<MemoryReading>
    ) {
        self.discovery = discovery
        self.processor = processor
        self.memory = memory
        Task { [weak self] in
            for await reading in Observations({ discovery.snapshot?.current }) {
                if let reading { self?.trackActivity(in: reading) }
            }
        }
    }

    /// Nil until the first reading is in. Does without the figures, which change more often than the servers do.
    var serverCount: Int? {
        discovery.snapshot?.current.projects.reduce(0) { $0 + $1.servers.count }
    }

    func isIdle(_ server: DevServer) -> Bool {
        if case .idle = activityWatch.activity(of: server.id) { true } else { false }
    }

    /// Nil until the first reading is in.
    var projects: [ProjectStatus]? {
        guard let reading = discovery.snapshot?.current else { return nil }
        let processor = processor.snapshot?.current
        let processorUse = Self.figures(of: reading, from: processor?.apps)
        let memoryUse = Self.figures(of: reading, from: memory.snapshot?.current.apps)
        // The CPU reading is taken more often, so it is the first to miss a server that has ended.
        let isOutdated = processor.map { $0.date > reading.date } ?? false
        return reading.projects.compactMap { project in
            let servers = project.servers
                .filter { !isOutdated || processorUse[$0.id] != nil }
                .map { server in
                    ServerStatus(
                        server: server,
                        projectName: project.name,
                        subfolder: project.subfolder(of: server),
                        processor: Self.total(of: server, in: processorUse),
                        memory: Self.total(of: server, in: memoryUse),
                        activity: activityWatch.activity(of: server.id)
                    )
                }
            return servers.isEmpty ? nil : ProjectStatus(project: project, servers: servers)
        }
    }

    private func trackActivity(in reading: ProjectReading) {
        guard let processor = processor.snapshot?.current else { return }
        let use = Self.figures(of: reading, from: processor.apps)
        let servers = reading.projects.flatMap(\.servers)
        activityWatch.observe(
            Dictionary(uniqueKeysWithValues: servers.map { server in
                let times = server.processes.compactMap { process in
                    use[process.id]?.value.map { (process.id, $0.time) }
                }
                return (server.id, Dictionary(uniqueKeysWithValues: times))
            }),
            at: processor.date
        )
    }

    private static func figures<Figures: Summable>(
        of reading: ProjectReading,
        from apps: [AppUsage<Figures>]?
    ) -> [ProcessIdentity: MeasuredValue<Figures>] {
        let wanted = Set(reading.projects.flatMap(\.servers).flatMap(\.processes).map(\.id))
        guard let apps, !wanted.isEmpty else { return [:] }
        return apps.reduce(into: [:]) { figures, app in
            for usage in app.processes where wanted.contains(usage.id) { figures[usage.id] = usage.figures }
        }
    }

    /// Leaves out processes that have ended since. Unavailable for a server that `figures` does not cover yet.
    private static func total<Figures: Summable>(
        of server: DevServer,
        in figures: [ProcessIdentity: MeasuredValue<Figures>]
    ) -> MeasuredValue<Figures> {
        let parts = server.processes.compactMap { figures[$0.id] }
        return parts.isEmpty ? .unavailable(.sourceNotReady) : .total(of: parts)
    }
}
