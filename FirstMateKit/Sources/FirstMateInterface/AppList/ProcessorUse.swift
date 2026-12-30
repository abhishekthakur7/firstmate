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

    func processes(of app: AppIdentity) -> [ProcessIdentity: Figures] {
        (apps[app]?.processes ?? []).reduce(into: [:]) { $0[$1.id] = $1.figures }
    }
}
