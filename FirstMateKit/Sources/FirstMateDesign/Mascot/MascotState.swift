public nonisolated enum MascotState: String, CaseIterable, Sendable {
    case steady, busy, struggling, hot
    /// The first readings are still arriving.
    case gathering
    /// There is nothing to show.
    case asleep
    /// A problem was just solved.
    case happy
}
