import Foundation

public struct SensorReading: Reading {
    public static let id = ReadingID("sensors")

    public let date: Date
    /// Only the sensors this Mac has, processor first.
    public let temperatures: [TemperatureSensor]
    public let fans: [Fan]
    /// Only devices that share their charge with macOS.
    public let accessories: [AccessoryBattery]
    public let power: [PowerFlow]
    /// Whether macOS reports the heat as serious or critical, at which point it slows the Mac down.
    public let isOverheating: Bool

    /// The hottest of the processor's temperatures.
    public var processor: TemperatureSensor? {
        temperatures.filter { $0.part.isProcessor }.max { $0.celsius < $1.celsius }
    }

    public var series: [SeriesID: Double] {
        var series: [SeriesID: Double] = [:]
        series[.processorTemperature] = processor?.celsius
        return series
    }

    public var figuresByApp: [AppIdentity: Double] { [:] }

    public init(
        date: Date,
        temperatures: [TemperatureSensor],
        fans: [Fan],
        accessories: [AccessoryBattery],
        power: [PowerFlow],
        isOverheating: Bool
    ) {
        self.date = date
        self.temperatures = temperatures
        self.fans = fans
        self.accessories = accessories
        self.power = power
        self.isOverheating = isOverheating
    }
}

extension SeriesID {
    public static let processorTemperature = SeriesID("sensors.processor")
}
