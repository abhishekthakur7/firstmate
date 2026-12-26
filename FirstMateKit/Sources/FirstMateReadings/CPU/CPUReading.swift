import Foundation

public struct CPUReading: Reading {
    public static let id = ReadingID("cpu")

    public let date: Date
    public let chipName: String
    public let load: CPULoad
    public let loadAverage: LoadAverage
    public let clusters: [CoreCluster]
    /// Busiest first.
    public let apps: [AppUsage<CPUFigures>]

    public var series: [SeriesID: Double] {
        [.cpuTotal: load.total, .cpuSystem: load.system]
    }

    public var figuresByApp: [AppIdentity: Double] { apps.figuresByApp(\.percent) }

    public init(
        date: Date,
        chipName: String,
        load: CPULoad,
        loadAverage: LoadAverage,
        clusters: [CoreCluster],
        apps: [AppUsage<CPUFigures>]
    ) {
        self.date = date
        self.chipName = chipName
        self.load = load
        self.loadAverage = loadAverage
        self.clusters = clusters

        let coreCount = clusters.reduce(0) { $0 + $1.cores.count }
        self.apps = Self.estimatingMacOS(in: apps, busyPercent: load.total * Double(coreCount)).ranked(by: \.percent)
    }

    /// macOS hides some of its own processes. The load that the other apps do not account for is then a
    /// better estimate of its use than the few figures it does give.
    private static func estimatingMacOS(
        in apps: [AppUsage<CPUFigures>],
        busyPercent: Double
    ) -> [AppUsage<CPUFigures>] {
        apps.map { app in
            guard app.app == .macOS, case .estimated(let known) = app.total else { return app }
            let others = apps.reduce(0) { $0 + ($1.app == .macOS ? 0 : $1.total.value?.percent ?? 0) }
            let estimate = CPUFigures(
                percent: max(known.percent, busyPercent - others),
                time: known.time,
                threads: known.threads
            )
            return AppUsage(app: .macOS, processes: app.processes, total: .estimated(estimate))
        }
    }
}

extension SeriesID {
    public static let cpuTotal = SeriesID("cpu.total")
    public static let cpuSystem = SeriesID("cpu.system")
}
