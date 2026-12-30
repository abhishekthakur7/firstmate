import FirstMateReadings
import Testing
@testable import FirstMateInterface

struct EmptyAlertLogTests {
    @Test(arguments: [
        // Alerts that cannot be read may exist, whatever is on now.
        ([false, false], .week, true, .unreadable),
        ([false, false], .week, false, .alertsOff),
        // Turning history on would not bring any alerts.
        ([false, false], .off, false, .alertsOff),
        ([true, false], .off, false, .historyOff),
        ([true, false], .week, false, .nothingKept(.week)),
    ] as [([Bool], HistoryRetention, Bool, EmptyAlertLog)])
    func reasonIsWhatKeepsAlertsFromBeingListed(
        areOn: [Bool], retention: HistoryRetention, isUnreadable: Bool, expected: EmptyAlertLog
    ) {
        let rules = zip(AlertKind.allCases, areOn).map { AlertRule($0, isOn: $1, limit: 1, window: 0) }
        #expect(EmptyAlertLog(rules: rules, retention: retention, isUnreadable: isUnreadable) == expected)
    }
}
