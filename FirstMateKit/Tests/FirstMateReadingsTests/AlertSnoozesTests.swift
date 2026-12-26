import Foundation
import Testing
import FirstMateReadings

@Suite struct AlertSnoozesTests {
    private let editor = AppIdentity.application(bundlePath: "/Applications/Editor.app")
    private let browser = AppIdentity.application(bundlePath: "/Applications/Browser.app")

    @Test func silencesOneKindOfAlertForOneAppUntilTomorrow() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Asia/Kolkata"))
        let evening = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 22)))
        let midnight = evening.addingTimeInterval(2 * 3600)
        var snoozes = AlertSnoozes()
        snoozes.add(.busyProcessor, for: editor, at: evening, calendar: calendar)

        #expect(snoozes.isSilenced(.busyProcessor, for: editor, at: midnight.addingTimeInterval(-1)))
        #expect(!snoozes.isSilenced(.busyProcessor, for: editor, at: midnight))
        #expect(!snoozes.isSilenced(.growingMemory, for: editor, at: evening))
        #expect(!snoozes.isSilenced(.busyProcessor, for: browser, at: evening))
        #expect(!snoozes.isSilenced(.busyProcessor, for: nil, at: evening))
    }
}
