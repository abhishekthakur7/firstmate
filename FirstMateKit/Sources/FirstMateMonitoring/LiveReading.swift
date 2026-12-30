import FirstMateReadings
import Observation

@MainActor
@Observable
public final class LiveReading<Value: Reading> {
    /// `nil` until the first reading arrives, and while a reading for someone watching has nobody watching.
    public private(set) var snapshot: ReadingSnapshot<Value>?

    func update(to reading: Value, recent: [ReadingSample]) {
        var summaries = snapshot?.summaries ?? [:]
        for (series, value) in reading.series {
            if summaries[series] == nil {
                summaries[series] = SeriesSummary(first: value, at: reading.date)
            } else {
                summaries[series]?.add(value, at: reading.date)
            }
        }
        snapshot = ReadingSnapshot(current: reading, recent: recent, summaries: summaries)
    }

    func clear() {
        snapshot = nil
    }
}
