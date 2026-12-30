import FirstMateReadings
import Testing
@testable import FirstMateInterface

struct EmptyAlertLogTests {
    @Test(arguments: [
        ([false, false], .week, .alertsOff),
        // Turning history on would not bring any alerts.
        ([false, false], .off, .alertsOff),
        ([true, false], .off, .historyOff),
        ([true, false], .week, .nothingKept(.week)),
    ] as [([Bool], HistoryRetention, EmptyAlertLog)])
    func reasonIsWhatKeepsAlertsFromBeingListed(areOn: [Bool], retention: HistoryRetention, expected: EmptyAlertLog) {
        let rules = zip(AlertKind.allCases, areOn).map { AlertRule($0, isOn: $1, limit: 1, window: 0) }
        #expect(EmptyAlertLog(rules: rules, retention: retention) == expected)
    }
}
