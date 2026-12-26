import Foundation

public struct DriveLedger: Sendable {
    private var previous: (date: Date, drives: [UInt64: DiskBytes])?

    public init() {}

    /// Returns `nil` when no drive was present in the previous observation.
    ///
    /// - Parameter drives: The bytes moved by each drive since it was attached, keyed by its I/O registry entry ID.
    public mutating func activity(of drives: [UInt64: DiskBytes], at date: Date) -> DriveActivity? {
        defer { previous = (date, drives) }
        guard let previous, date > previous.date else { return nil }
        // A drive attached since then has no earlier counter to compare with, so it is left out.
        let moved = drives.compactMap { id, bytes in previous.drives[id].flatMap(bytes.moved) }
        guard !moved.isEmpty else { return nil }
        let sum = moved.reduce(.zero, +)
        return DriveActivity(rate: DiskRate(sum, over: date.timeIntervalSince(previous.date)), moved: sum)
    }
}
