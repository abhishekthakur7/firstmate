import Foundation

public enum ServerActivity: Equatable, Sendable {
    case working
    /// - Parameter isExact: False when the server was already idle when First Mate began to watch it, so it may
    ///   have been idle for longer.
    case idle(since: Date, isExact: Bool)
}
