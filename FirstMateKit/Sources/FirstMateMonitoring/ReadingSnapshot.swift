import FirstMateReadings

public struct ReadingSnapshot<Value: Reading>: Sendable {
    public let current: Value
    /// The samples of the last `Monitor.liveSpan` seconds, oldest first.
    public let recent: [ReadingSample]
    /// Covers the time since monitoring began.
    public let summaries: [SeriesID: SeriesSummary]
}
