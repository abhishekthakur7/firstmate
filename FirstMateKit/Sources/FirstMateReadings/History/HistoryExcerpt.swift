/// What a `HistoryStore` found when asked for samples. They are oldest first.
public enum HistoryExcerpt: Sendable {
    case read([ReadingSample])
    /// Saved history could not be read, which says nothing about what it holds.
    case unreadable(stillInMemory: [ReadingSample])

    /// Everything there is to go on, for uses that make do with the last few minutes.
    public var samples: [ReadingSample] {
        switch self {
        case .read(let samples), .unreadable(let samples): samples
        }
    }
}
