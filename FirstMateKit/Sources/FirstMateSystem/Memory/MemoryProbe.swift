import FirstMateReadings

public actor MemoryProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.activity

    public init() {}

    public func read(_ observation: ProcessObservation) async -> MemoryReading? {
        let census = observation.census
        let counters = await observation.counters
        guard let composition = MemoryStatistics.composition() else { return nil }
        return MemoryReading(
            date: census.date,
            composition: composition,
            pressure: MemoryStatistics.pressure(),
            swap: MemoryStatistics.swap(),
            apps: census.usage(
                processes: counters.processes.mapValues { MemoryFigures(footprint: Double($0.footprint)) },
                coalitions: counters.coalitions.compactMapValues { coalition in
                    coalition.footprint.map { MemoryFigures(footprint: Double($0)) }
                }
            )
        )
    }
}
