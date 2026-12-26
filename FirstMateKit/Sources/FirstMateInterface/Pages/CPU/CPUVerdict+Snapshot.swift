import FirstMateMonitoring
import FirstMateReadings

extension CPUVerdict {
    init(_ snapshot: ReadingSnapshot<CPUReading>) {
        self.init(recent: snapshot.recent)
    }
}
