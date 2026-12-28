import Foundation
import Testing
import FirstMateReadings

struct AlertSnoozesTests {
    private static let editor = AppIdentity.application(bundlePath: "/Applications/Editor.app")
    private static let browser = AppIdentity.application(bundlePath: "/Applications/Browser.app")

    /// The snooze is set two hours before midnight.
    @Test(arguments: [
        (AlertKind.busyProcessor, Optional(editor), -1.0, true),
        (.busyProcessor, editor, 0, false),
        (.growingMemory, editor, -7200, false),
        (.busyProcessor, browser, -7200, false),
        (.busyProcessor, nil, -7200, false),
    ])
    func snoozeSilencesOneKindForOneAppUntilTomorrow(
        kind: AlertKind,
        app: AppIdentity?,
        secondsAfterMidnight: TimeInterval,
        isSilenced: Bool
    ) throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Asia/Kolkata"))
        let evening = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 22)))
        let midnight = evening.addingTimeInterval(2 * 3600)
        var snoozes = AlertSnoozes()
        snoozes.add(.busyProcessor, for: Self.editor, at: evening, calendar: calendar)

        let date = midnight.addingTimeInterval(secondsAfterMidnight)
        #expect(snoozes.isSilenced(kind, for: app, at: date) == isSilenced)
    }
}
