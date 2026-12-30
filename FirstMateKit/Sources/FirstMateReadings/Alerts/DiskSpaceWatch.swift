import Foundation

/// Raises an alert when free space on the startup disk has stayed below the limit for the rule's window, and
/// another only after the disk has recovered for as long.
struct DiskSpaceWatch: Sendable {
    /// The disk has recovered once this many times the limit is free. Caches and swap move free space by a
    /// gigabyte or two, so without the margin a disk close to the limit would raise one alert after another.
    private static let recoveryFactor = 1.2

    private(set) var rule: AlertRule
    private var isRaised = false
    private var latest: (date: Date, free: Double)?
    /// Since when free space has been on the other side of the limit, or of the recovered level after an alert.
    private var crossedSince: Date?

    init(rule: AlertRule) {
        self.rule = rule
    }

    /// An alert raised under the old limit does not stand in for one under a new limit that has yet to be crossed.
    mutating func apply(_ rule: AlertRule) {
        if rule.limit != self.rule.limit {
            crossedSince = nil
            if let latest, latest.free >= rule.limit { isRaised = false }
        }
        self.rule = rule
    }

    /// - Parameter longestStep: The longest time between two readings for which space counts as having stayed put.
    mutating func observe(_ reading: DiskReading, longestStep: TimeInterval) -> RaisedAlert? {
        guard let volume = reading.startupVolume, volume.total > 0 else { return nil }
        let followsLatest = latest.map { (0...longestStep).contains(reading.date.timeIntervalSince($0.date)) } ?? false
        latest = (reading.date, volume.free)
        let hasCrossed = isRaised ? volume.free >= rule.limit * Self.recoveryFactor : volume.free < rule.limit
        guard hasCrossed else {
            crossedSince = nil
            return nil
        }
        // For a minute at a time macOS can misjudge the space it frees on demand, so one figure proves nothing.
        let start = followsLatest ? crossedSince ?? reading.date : reading.date
        crossedSince = start
        guard reading.date.timeIntervalSince(start) >= rule.window else { return nil }
        crossedSince = nil
        isRaised.toggle()
        guard isRaised else { return nil }
        return RaisedAlert(.lowDiskSpace(free: volume.free, total: volume.total), under: rule, at: reading.date)
    }
}
