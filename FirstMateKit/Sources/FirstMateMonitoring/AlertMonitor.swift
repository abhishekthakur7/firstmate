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

    public func apply(_ rules: [AlertRule]) {
        watch.apply(rules)
    }

    func check<Value: Reading>(_ reading: Value) async {
        if resumedReadings.insert(Value.id).inserted {
            for (kind, span) in watch.spansToResume(from: Value.id) {
                let samples = await history.samples(of: Value.id, since: reading.date.addingTimeInterval(-span))
                watch.resume(kind, from: samples)
            }
        }
        for alert in watch.observe(reading) {
            await log.record(alert)
            announce.yield(alert)
        }
    }
}
