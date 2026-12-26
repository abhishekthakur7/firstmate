public enum Voice: Sendable {
    /// Everyday phrases: "Using the most".
    case plain
    /// Short, system-style labels: "Top app".
    case terse

    public func pick(plain: String, terse: String) -> String {
        switch self {
        case .plain: plain
        case .terse: terse
        }
    }
}
