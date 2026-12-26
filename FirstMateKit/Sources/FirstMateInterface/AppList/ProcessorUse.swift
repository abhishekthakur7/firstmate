import FirstMateReadings

/// What apps and processes use of the processor, for tables about another reading.
struct ProcessorUse {
    typealias Figures = MeasuredValue<CPUFigures>

    private let apps: [AppIdentity: AppUsage<CPUFigures>]

    /// - Parameter reading: `nil` until the first one is in. Every figure is unavailable until then.
    init(_ reading: CPUReading?) {
        apps = Dictionary(uniqueKeysWithValues: reading?.apps.map { ($0.app, $0) } ?? [])
    }

    func figures(of app: AppIdentity) -> Figures {
        apps[app]?.total ?? .unavailable(.sourceNotReady)
    }

    /// Percent of one core. Processes without a figure are left out.
    func percents(in app: AppIdentity) -> [ProcessIdentity: Double] {
        (apps[app]?.processes ?? []).reduce(into: [:]) { $0[$1.id] = $1.figures.value?.percent }
    }

    func figures(of processes: some Collection<ProcessIdentity>, in app: AppIdentity) -> Figures {
        let wanted = Set(processes)
        let known = apps[app]?.processes.filter { wanted.contains($0.id) } ?? []
        return known.isEmpty ? .unavailable(.sourceNotReady) : .total(of: known.map(\.figures))
    }
}
