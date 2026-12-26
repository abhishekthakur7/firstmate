import Foundation

/// Raises an alert when memory pressure reaches the limit, and another only after it has stayed below
/// the limit for `recoveryTime`.
struct MemoryPressureWatch: Sendable {
    /// Pressure swings back and forth while macOS frees memory.
    private static let recoveryTime: TimeInterval = 60

    var rule: AlertRule
    private var isRaised = false
    private var belowSince: Date?

    init(rule: AlertRule) {
        self.rule = rule
    }

    mutating func observe(_ reading: MemoryReading) -> RaisedAlert? {
        guard let pressure = reading.pressure else { return nil }
        guard Double(pressure.rawValue) >= rule.limit else {
            let recoveryStart = belowSince ?? reading.date
            belowSince = recoveryStart
            if reading.date.timeIntervalSince(recoveryStart) >= Self.recoveryTime { isRaised = false }
            return nil
        }
        belowSince = nil
        guard !isRaised else { return nil }
        isRaised = true
        let holder: AppUsage<MemoryFigures>? = switch MemoryVerdict(reading) {
        case .tight(let app), .short(let app): app
        case .comfortable, .unknown: nil
        }
        return RaisedAlert(
            .memoryPressure(pressure, holder: holder?.app, footprint: holder?.total.value?.footprint ?? 0),
            under: rule,
            at: reading.date
        )
    }
}
