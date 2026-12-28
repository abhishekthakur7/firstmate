/// Judges from one check of a tap to the next whether it still works and whether it is still needed.
public struct TapWatch: Sendable {
    public enum Verdict: Sendable {
        case healthy, stalled
        /// Unneeded for long enough to return to standby.
        case idle
    }

    /// Core Audio asks for sound every few milliseconds while an app plays.
    private static let stallTimeout = Duration.seconds(1)
    /// Long enough to keep the tap running between two songs.
    private static let idleTimeout = Duration.seconds(5)

    /// Since when every check has seen the app playing and the tap not running. An earlier check cannot count:
    /// the tap starts only with the app's first sound, and an idle app is checked less often than once per
    /// `stallTimeout`.
    private var unresponsiveSince: SuspendingClock.Instant?
    /// When the app was last playing, or the tap was last not running.
    private var lastNeeded: SuspendingClock.Instant

    public init(isPlaying: Bool, now: SuspendingClock.Instant) {
        unresponsiveSince = isPlaying ? now : nil
        lastNeeded = now
    }

    public mutating func check(isPlaying: Bool, isRunning: Bool, now: SuspendingClock.Instant) -> Verdict {
        unresponsiveSince = isPlaying && !isRunning ? unresponsiveSince ?? now : nil
        if isPlaying || !isRunning { lastNeeded = now }
        if let unresponsiveSince, now - unresponsiveSince > Self.stallTimeout { return .stalled }
        if now - lastNeeded > Self.idleTimeout {
            lastNeeded = now
            return .idle
        }
        return .healthy
    }
}
