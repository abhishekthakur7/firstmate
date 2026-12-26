import FirstMateMonitoring
import FirstMateReadings

extension MemoryVerdict {
    init(_ snapshot: ReadingSnapshot<MemoryReading>) {
        self.init(snapshot.current)
    }
}
