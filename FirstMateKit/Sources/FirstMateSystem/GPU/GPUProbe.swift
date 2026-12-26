import FirstMateReadings
import Foundation

public actor GPUProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    private let chip = GraphicsChip()
    private var ledger = UsageLedger<GPUTotal>()

    public init() {}

    public func read(_ observation: ProcessObservation) async -> GPUReading? {
        let census = observation.census
        let counters = await observation.counters
        guard let apps = ledger.usage(
            processes: processTotals(for: census, counters: counters.processes),
            coalitions: counters.coalitionTotals { GPUTotal(gpuTime: $0.gpuTime, cpuTime: $0.cpuTime) },
            in: census,
            processesAreEstimates: true
        ) else { return nil }

        let statistics = chip?.statistics()
        return GPUReading(
            date: census.date,
            chipName: chip?.name,
            coreCount: chip?.coreCount,
            load: statistics?.load,
            memory: statistics?.memory,
            neuralEngineMemory: Self.neuralEngineMemory(of: counters.processes, in: census),
            apps: apps
        )
    }

    /// The driver lists every process that uses the GPU, so one it does not list has used none.
    private func processTotals(
        for census: AppCensus,
        counters: [ProcessIdentity: ProcessCounters]
    ) -> [ProcessIdentity: GPUTotal] {
        guard let times = chip?.timesByProcess() else { return [:] }
        return census.processes.reduce(into: [:]) { totals, process in
            totals[process.id] = GPUTotal(
                gpuTime: times[process.id.pid] ?? 0,
                cpuTime: counters[process.id]?.cpuTime
            )
        }
    }

    private static func neuralEngineMemory(
        of counters: [ProcessIdentity: ProcessCounters],
        in census: AppCensus
    ) -> MeasuredValue<Int64> {
        guard !counters.isEmpty else { return .unavailable(.ownedByAnotherUser) }
        let bytes = counters.values.reduce(0) { $0 + $1.neuralEngineMemory }
        return counters.count == census.processes.count ? .measured(bytes) : .estimated(bytes)
    }
}
