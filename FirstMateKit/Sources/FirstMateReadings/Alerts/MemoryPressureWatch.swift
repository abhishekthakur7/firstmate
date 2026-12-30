import Foundation

/// Raises an alert when memory pressure reaches the limit, and another only when it rises further or after it
/// has stayed below the limit for `recoveryTime`.
struct MemoryPressureWatch: Sendable {
    /// Pressure swings back and forth while macOS frees memory.
    private static let recoveryTime: TimeInterval = 60

    var rule: AlertRule
    /// The highest pressure reported since the last recovery, and the app that report named.
    private var raised: (pressure: MemoryPressure, holder: AppIdentity?)?
    private var belowSince: Date?

    init(rule: AlertRule) {
        self.rule = rule
    }

    /// Treats the pressure in an alert as already reported.
    mutating func resume(from alert: RaisedAlert) {
        if case .memoryPressure(let pressure, let holder, _) = alert.cause { raised = (pressure, holder) }
    }

    /// Lets pressure that is still at the limit be reported again if the last report named this app.
    mutating func forget(_ app: AppIdentity) {
        if raised?.holder == app { raised = nil }
    }

    mutating func observe(_ reading: MemoryReading) -> RaisedAlert? {
        guard let pressure = reading.pressure else { return nil }
        guard Double(pressure.rawValue) >= rule.limit else {
            let recoveryStart = belowSince ?? reading.date
            belowSince = recoveryStart
            if reading.date.timeIntervalSince(recoveryStart) >= Self.recoveryTime { raised = nil }
            return nil
        }
        belowSince = nil
        if let raised, pressure.rawValue <= raised.pressure.rawValue { return nil }
        let holder: AppUsage<MemoryFigures>? = switch MemoryVerdict(reading) {
        case .tight(let app), .short(let app): app
        case .comfortable, .unknown: nil
        }
        raised = (pressure, holder?.app)
        return RaisedAlert(
            .memoryPressure(pressure, holder: holder?.app, footprint: holder?.total.value?.footprint ?? 0),
            under: rule,
            at: reading.date
        )
    }
}
