/// What a store of saved samples or alerts found when asked for them.
public enum Excerpt<Element: Sendable>: Sendable {
    case read([Element])
    /// What is saved could not be read, which says nothing about what it holds.
    case unreadable(stillInMemory: [Element])

    /// Everything there is to go on, for uses that make do with what is still in memory.
    public var contents: [Element] {
        switch self {
        case .read(let contents), .unreadable(let contents): contents
        }
    }

    public var isUnreadable: Bool {
        if case .unreadable = self { true } else { false }
    }
}
