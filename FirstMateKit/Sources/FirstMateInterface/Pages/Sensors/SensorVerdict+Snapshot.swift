import FirstMateMonitoring
import FirstMateReadings

extension SensorVerdict {
    init(_ snapshot: ReadingSnapshot<SensorReading>) {
        self.init(
            isOverheating: snapshot.current.isOverheating,
            isEstimate: snapshot.current.processor?.isEstimate ?? false,
            recent: snapshot.recent
        )
    }
}
