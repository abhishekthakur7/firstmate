import FirstMateReadings

public struct KernelResourceMeter: ResourceMeter {
    private let coalitions = CoalitionMeter()

    public init() {}

    /// Leaves out processes and coalitions that the kernel does not answer for.
    public func counters(for census: AppCensus) -> ResourceCounters {
        ResourceCounters(
            processes: census.processes.reduce(into: [:]) { counters, process in
                counters[process.id] = ProcessCounters(ofProcess: process.id.pid)
            },
            coalitions: census.processesByCoalition.keys.reduce(into: [:]) { counters, coalition in
                counters[coalition] = coalitions.counters(of: coalition)
            }
        )
    }
}
