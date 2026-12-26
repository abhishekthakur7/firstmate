import Foundation

public struct MemoryReading: Reading {
    public static let id = ReadingID("memory")

    public let date: Date
    public let composition: MemoryComposition
    public let pressure: MemoryPressure?
    public let swap: SwapSpace?
    /// Largest first.
    public let apps: [AppUsage<MemoryFigures>]

    public var usedPercent: Double { composition.used / composition.total * 100 }

    public var series: [SeriesID: Double] { [.memoryUsed: usedPercent] }

    public var figuresByApp: [AppIdentity: Double] { apps.figuresByApp(\.footprint) }

    public init(
        date: Date,
        composition: MemoryComposition,
        pressure: MemoryPressure?,
        swap: SwapSpace?,
        apps: [AppUsage<MemoryFigures>]
    ) {
        self.date = date
        self.composition = composition
        self.pressure = pressure
        self.swap = swap
        self.apps = apps.ranked(by: \.footprint)
    }
}

extension SeriesID {
    /// Percent of the Mac's memory.
    public static let memoryUsed = SeriesID("memory.used")
}
