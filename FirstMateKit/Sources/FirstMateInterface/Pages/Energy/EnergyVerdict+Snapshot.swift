import FirstMateMonitoring
import FirstMateReadings

extension EnergyVerdict {
    init(_ snapshot: ReadingSnapshot<EnergyReading>) {
        self.init(battery: snapshot.current.battery, recent: snapshot.recent)
    }
}
