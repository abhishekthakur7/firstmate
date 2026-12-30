import FirstMateReadings
import Foundation

public actor AlertMonitor {
    /// Each alert is logged before it is sent here.
    public nonisolated let raised: AsyncStream<RaisedAlert>

    private let announce: AsyncStream<RaisedAlert>.Continuation
    private let history: any HistoryStore
    private let log: any AlertLog
    private var watch: AlertWatch
    private var resumedReadings: Set<ReadingID> = []

    public init(rules: [AlertRule], history: any HistoryStore, log: any AlertLog) {
        (raised, announce) = AsyncStream.makeStream()
        self.history = history
        self.log = log
        watch = AlertWatch(rules: rules)
    }

    public func apply(_ rules: [AlertRule]) async {
        let earlier = watch.spansToResume
        watch.apply(rules)
        for (kind, span) in watch.spansToResume where earlier[kind] != nil && earlier[kind] != span {
            let samples = await history.samples(of: kind.reading, since: .now.addingTimeInterval(-span)).contents
            // The rule may have changed again meanwhile.
            if watch.spansToResume[kind] == span { watch.refill(kind, from: samples) }
        }
    }

    public func snooze(_ kind: AlertKind, for app: AppIdentity, until end: Date) {
        watch.snooze(kind, for: app, until: end)
    }

    func check<Value: Reading>(_ reading: Value) async {
        if resumedReadings.insert(Value.id).inserted {
            for (kind, span) in watch.spansToResume where kind.reading == Value.id {
                let start = reading.date.addingTimeInterval(-span)
                let samples = await history.samples(of: Value.id, since: start).contents
                watch.resume(kind, from: samples)
            }
            if Value.id == MemoryReading.id { watch.resume(from: await log.alerts().contents, at: reading.date) }
        }
        for alert in watch.observe(reading) {
            await log.record(alert)
            announce.yield(alert)
        }
    }
}
