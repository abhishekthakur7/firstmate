import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct ResponsivenessReadingTests {
    private let app = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private let helper = process(11, at: "/Applications/Notes.app/Contents/Helpers/Sync")

    private func reading(unresponsive: ProcessRecord) -> ResponsivenessReading {
        ResponsivenessReading(date: .now, unresponsive: [unresponsive.id])
    }

    @Test func anAppIsJudgedByItsMainProcessAndNotByAHelper() {
        let whole = ActionTarget(app: app, processes: [main, helper])
        #expect(reading(unresponsive: main).isUnresponsive(whole))
        #expect(!reading(unresponsive: helper).isUnresponsive(whole))
        #expect(reading(unresponsive: helper).isUnresponsive(ActionTarget(process: helper, of: app)))
        #expect(!reading(unresponsive: main).isUnresponsive(ActionTarget(process: helper, of: app)))
    }

    @Test func aToolIsFlaggedButMacOSAsAWholeIsNot() {
        let tool = process(12, at: "/opt/homebrew/bin/viewer")
        let toolTarget = ActionTarget(app: .tool(executablePath: tool.executablePath), processes: [tool])
        #expect(reading(unresponsive: tool).isUnresponsive(toolTarget))
        let dock = process(13, at: "/System/Library/CoreServices/Dock.app/Contents/MacOS/Dock")
        #expect(!reading(unresponsive: dock).isUnresponsive(ActionTarget(app: .macOS, processes: [dock])))
        #expect(reading(unresponsive: dock).isUnresponsive(ActionTarget(process: dock, of: .macOS)))
    }
}
