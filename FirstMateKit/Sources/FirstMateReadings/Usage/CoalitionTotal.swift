import Foundation

/// What a coalition has used since it was created, including by processes that have ended.
public struct CoalitionTotal<Total: Sendable>: Sendable {
    public let total: Total
    /// How long the coalition has had a process running.
    public let activeTime: TimeInterval

    public init(_ total: Total, activeTime: TimeInterval) {
        self.total = total
        self.activeTime = activeTime
    }
}
