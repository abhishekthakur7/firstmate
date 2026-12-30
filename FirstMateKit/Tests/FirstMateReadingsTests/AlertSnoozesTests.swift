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
        let (snoozes, midnight) = try editorSnoozedBeforeMidnight()
        let date = midnight.addingTimeInterval(secondsAfterMidnight)
        #expect(snoozes.isSilenced(kind, for: app, at: date) == isSilenced)
    }

    @Test func snoozeIsListedOnceUntilMidnight() throws {
        var (snoozes, midnight) = try editorSnoozedBeforeMidnight()
        snoozes.add(.busyProcessor, for: Self.editor, at: midnight - 60, calendar: try calendar())
        #expect(snoozes.inForce(at: midnight - 1).map(\.app) == [Self.editor])
        #expect(snoozes.inForce(at: midnight).isEmpty)
    }

    @Test func removedSnoozeNoLongerSilences() throws {
        var (snoozes, midnight) = try editorSnoozedBeforeMidnight()
        snoozes.add(.growingMemory, for: Self.editor, at: midnight - 60, calendar: try calendar())
        snoozes.remove(try #require(snoozes.inForce(at: midnight - 1).first))
        #expect(!snoozes.isSilenced(.busyProcessor, for: Self.editor, at: midnight - 1))
        #expect(snoozes.isSilenced(.growingMemory, for: Self.editor, at: midnight - 1))
    }

    private func editorSnoozedBeforeMidnight() throws -> (snoozes: AlertSnoozes, midnight: Date) {
        let calendar = try calendar()
        let evening = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 22)))
        var snoozes = AlertSnoozes()
        snoozes.add(.busyProcessor, for: Self.editor, at: evening, calendar: calendar)
        return (snoozes, evening.addingTimeInterval(2 * 3600))
    }

    private func calendar() throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Asia/Kolkata"))
        return calendar
    }
}
