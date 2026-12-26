/// The kernel's group for one launched app or service, including everything it starts.
public struct CoalitionID: Hashable, Sendable {
    public let rawValue: UInt64

    public init(_ rawValue: UInt64) {
        self.rawValue = rawValue
    }
}
