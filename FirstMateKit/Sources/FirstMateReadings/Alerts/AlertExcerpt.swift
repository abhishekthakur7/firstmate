/// What an `AlertLog` found. The alerts are newest first.
public enum AlertExcerpt: Sendable {
    case read([RaisedAlert])
    /// Saved alerts could not be read, which says nothing about how many there are.
    case unreadable(stillInMemory: [RaisedAlert])

    /// Everything there is to go on.
    public var alerts: [RaisedAlert] {
        switch self {
        case .read(let alerts), .unreadable(let alerts): alerts
        }
    }

    public var isUnreadable: Bool {
        if case .unreadable = self { true } else { false }
    }
}
