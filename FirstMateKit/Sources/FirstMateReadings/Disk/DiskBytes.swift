import Foundation

public struct DiskBytes: RunningTotal, Summable {
    public let read: UInt64
    public let written: UInt64

    public static let zero = DiskBytes(read: 0, written: 0)

    public init(read: UInt64, written: UInt64) {
        self.read = read
        self.written = written
    }

    public static func + (lhs: Self, rhs: Self) -> Self {
        DiskBytes(read: lhs.read + rhs.read, written: lhs.written + rhs.written)
    }

    public func figures(since earlier: Self, over seconds: TimeInterval) -> DiskRate? {
        moved(since: earlier).map { DiskRate($0, over: seconds) }
    }

    /// `nil` when a counter has fallen, which means it was reset.
    func moved(since earlier: Self) -> Self? {
        guard read >= earlier.read, written >= earlier.written else { return nil }
        return DiskBytes(read: read - earlier.read, written: written - earlier.written)
    }
}
