import FirstMateReadings
import Foundation

public actor SensorProbe: ReadingProbe {
    public nonisolated let group = ReadingGroup.sensors

    private struct Instruments {
        let thermometers: Thermometers
        let fans: FanGauges
        let power: PowerMeters

        init?() {
            guard let controller = SystemManagementController() else { return nil }
            let keys = controller.keys()
            let die = DieSensors(chipName: ProcessorDescription().chipName, keys: keys)
            thermometers = Thermometers(controller: controller, die: die)
            fans = FanGauges(controller: controller, keys: keys)
            power = PowerMeters(controller: controller)
        }
    }

    private lazy var instruments = Instruments()
    private let accessories = AccessoryBatteries()

    public init() {}

    public func read(_ observation: ProcessObservation) -> SensorReading? {
        SensorReading(
            date: observation.census.date,
            temperatures: instruments?.thermometers.read() ?? [],
            fans: instruments?.fans.read() ?? [],
            accessories: accessories.read(),
            power: instruments?.power.read() ?? [],
            isOverheating: [.serious, .critical].contains(ProcessInfo.processInfo.thermalState)
        )
    }
}
