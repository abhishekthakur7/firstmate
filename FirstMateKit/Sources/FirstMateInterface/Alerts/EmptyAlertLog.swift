import FirstMateReadings

/// Why the alert log has nothing to show.
enum EmptyAlertLog: Equatable {
    /// Every rule is off, so nothing can be raised.
    case alertsOff
    case historyOff
    /// Not proof that nothing was raised in that time, because history may have been cleared or have only begun.
    case nothingKept(HistoryRetention)

    init(rules: [AlertRule], retention: HistoryRetention) {
        if !rules.contains(where: \.isOn) {
            self = .alertsOff
        } else if retention == .off {
            self = .historyOff
        } else {
            self = .nothingKept(retention)
        }
    }
}
