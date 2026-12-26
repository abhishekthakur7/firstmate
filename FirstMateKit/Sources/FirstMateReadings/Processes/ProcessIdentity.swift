import Foundation

/// Includes the start time, because the kernel reuses process numbers.
public struct ProcessIdentity: Hashable, Codable, Sendable {
    public let pid: Int32
    public let startedAt: Date

    public init(pid: Int32, startedAt: Date) {
        self.pid = pid
        self.startedAt = startedAt
    }

    /// Every reading makes thousands of lookups. Leaving out the date makes them cheaper, and two identities
    /// hardly ever share a number.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(pid)
    }
}
