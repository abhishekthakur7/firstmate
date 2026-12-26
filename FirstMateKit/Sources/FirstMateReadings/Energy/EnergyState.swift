public enum EnergyState: Equatable, Sendable {
    case preventingSleep
    /// Slowed down by macOS because it is idle and out of sight.
    case napping
}
