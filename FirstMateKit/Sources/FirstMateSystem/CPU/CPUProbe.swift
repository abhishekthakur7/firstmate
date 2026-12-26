import Darwin
import FirstMateReadings
import Foundation

public actor CPUProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private let processor = ProcessorDescription()
    private var ticks = CoreTicks.now()
    private var ledger = CPULedger()

    public init() {}

    public func read(_ observation: ProcessObservation) async -> CPUReading? {
        let census = observation.census
        let counters = await observation.counters
        let previousTicks = ticks
        ticks = CoreTicks.now()
        guard
            let apps = ledger.usage(of: Self.cpuCounters(in: counters), in: census),
            let loads = CoreTicks.loads(from: previousTicks, to: ticks)
        else { return nil }

        return CPUReading(
            date: census.date,
            chipName: processor.chipName,
            load: CPULoad(
                user: loads.map(\.user).reduce(0, +) / Double(loads.count),
                system: loads.map(\.system).reduce(0, +) / Double(loads.count)
            ),
            loadAverage: Self.loadAverage(),
            clusters: processor.clusters(of: loads),
            apps: apps
        )
    }

    private static func cpuCounters(in counters: ResourceCounters) -> CPUCounters {
        CPUCounters(
            processes: counters.processes.compactMapValues { process in
                process.threads.map {
                    .init(time: process.cpuTime, endedChildrenTime: process.endedChildrenTime, threads: $0)
                }
            },
            coalitions: counters.coalitionTotals(\.cpuTime)
        )
    }

    private static func loadAverage() -> LoadAverage {
        var averages = [0.0, 0.0, 0.0]
        getloadavg(&averages, 3)
        return LoadAverage(oneMinute: averages[0], fiveMinutes: averages[1], fifteenMinutes: averages[2])
    }
}
