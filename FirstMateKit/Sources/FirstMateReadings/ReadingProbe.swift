public protocol ReadingProbe<Output>: Sendable {
    associatedtype Output: Reading

    /// Decides how often the probe is read.
    var group: ReadingGroup { get }

    /// Whether the readings are of use only while the window or the popover is on screen. The probe is not read
    /// at other times, so its readings must not go into history, alerts or the menu bar.
    var isOnlyForWatching: Bool { get }

    /// Returns `nil` until there is something to report. Many probes first need two observations to compare.
    func read(_ observation: ProcessObservation) async -> Output?
}

extension ReadingProbe {
    public var isOnlyForWatching: Bool { false }
}
