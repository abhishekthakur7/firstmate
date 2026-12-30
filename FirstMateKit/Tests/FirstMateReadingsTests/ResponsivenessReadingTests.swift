import Foundation
import Testing
@testable import FirstMateReadings

struct ResponsivenessReadingTests {
    private static let app = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private static let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private static let helper = process(11, at: "/Applications/Notes.app/Contents/Helpers/Sync")
    private static let wholeApp = ActionTarget(app: app, processes: [main, helper])
    private static let helperAlone = ActionTarget(process: helper, of: app)
    private static let tool = process(12, at: "/opt/homebrew/bin/viewer")
    private static let dock = process(13, at: "/System/Library/CoreServices/Dock.app/Contents/MacOS/Dock")

    @Test(arguments: [
        (main, wholeApp, true),
        (helper, wholeApp, false),
        (helper, helperAlone, true),
        (main, helperAlone, false),
        // A tool has no bundle to tell its main process by.
        (tool, ActionTarget(app: .tool(executablePath: tool.executablePath), processes: [tool]), true),
        // macOS as a whole never counts, though one of its processes can.
        (dock, ActionTarget(app: .macOS, processes: [dock]), false),
        (dock, ActionTarget(process: dock, of: .macOS), true),
    ])
    func targetIsUnresponsiveOnlyThroughProcessItIsJudgedBy(
        unresponsive: ProcessRecord,
        target: ActionTarget,
        expected: Bool
    ) {
        let reading = ResponsivenessReading(date: .now, unresponsive: [unresponsive.id])
        #expect(reading.isUnresponsive(target) == expected)
    }

    @Test func helpersAreLookedIntoOnlyForAppsWithoutMainProgram() {
        let service = process(14, at: "/usr/libexec/sharingd")
        let iPadApp = process(15, at: "/Applications/Chess.app/Wrapper/Chess.app/Chess")
        let census = AppCensus(
            date: .now, processes: [Self.main, Self.helper, Self.tool, Self.dock, service, iPadApp]
        )
        let candidates = ResponsivenessReading.candidates(in: census).map(\.id)
        #expect(Set(candidates) == Set([Self.main, Self.tool, Self.dock, iPadApp].map(\.id)))
    }
}
