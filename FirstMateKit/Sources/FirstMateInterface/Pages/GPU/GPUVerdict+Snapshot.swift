import FirstMateMonitoring
import FirstMateReadings

extension GPUVerdict {
    init(_ snapshot: ReadingSnapshot<GPUReading>) {
        self.init(recent: snapshot.recent)
    }
}
