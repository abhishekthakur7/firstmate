import FirstMateMonitoring
import FirstMateReadings

extension DiskVerdict {
    init(_ snapshot: ReadingSnapshot<DiskReading>) {
        self.init(startupVolume: snapshot.current.startupVolume, recent: snapshot.recent)
    }
}
