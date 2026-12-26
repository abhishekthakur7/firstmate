import Foundation

/// A cumulative count that macOS keeps for a process or coalition.
public protocol RunningTotal: Sendable {
    associatedtype Figures: Summable

    static var zero: Self { get }

    /// Returns `nil` if the total has fallen, which means that macOS started counting again.
    func figures(since earlier: Self, over seconds: TimeInterval) -> Figures?
}
