public protocol ReadingProbe<Output>: Sendable {
    associatedtype Output: Reading

    /// Decides how often the probe is read.
    var group: ReadingGroup { get }

    /// Returns `nil` until there is something to report. Many probes first need two observations to compare.
    func read(_ observation: ProcessObservation) async -> Output?
}
