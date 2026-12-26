import Foundation

public struct GPUReading: Reading {
    public static let id = ReadingID("gpu")

    public let date: Date
    public let chipName: String?
    public let coreCount: Int?
    /// Percent of the chip's capacity.
    public let load: Double?
    /// Bytes of main memory in use for graphics.
    public let memory: Int64?
    /// Bytes of main memory in use by the Neural Engine.
    public let neuralEngineMemory: MeasuredValue<Int64>
    /// Busiest first.
    public let apps: [AppUsage<GPUFigures>]

    public var series: [SeriesID: Double] {
        load.map { [.gpuLoad: $0] } ?? [:]
    }

    public var figuresByApp: [AppIdentity: Double] { apps.figuresByApp(\.percent) }

    public init(
        date: Date,
        chipName: String?,
        coreCount: Int?,
        load: Double?,
        memory: Int64?,
        neuralEngineMemory: MeasuredValue<Int64>,
        apps: [AppUsage<GPUFigures>]
    ) {
        self.date = date
        self.chipName = chipName
        self.coreCount = coreCount
        self.load = load
        self.memory = memory
        self.neuralEngineMemory = neuralEngineMemory
        self.apps = apps.ranked(by: \.percent)
    }
}

extension SeriesID {
    public static let gpuLoad = SeriesID("gpu.load")
}
