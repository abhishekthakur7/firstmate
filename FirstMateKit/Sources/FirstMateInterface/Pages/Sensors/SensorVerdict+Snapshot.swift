import FirstMateMonitoring
import FirstMateReadings

extension SensorVerdict {
    init(_ snapshot: ReadingSnapshot<SensorReading>) {
        self.init(isOverheating: snapshot.current.isOverheating, recent: snapshot.recent)
    }
}
