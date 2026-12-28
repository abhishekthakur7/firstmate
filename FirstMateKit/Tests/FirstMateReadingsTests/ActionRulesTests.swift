import Testing
@testable import FirstMateReadings

struct ActionRulesTests {
    private static let rules = ActionRules(ownPID: 50)
    private static let notes = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private static let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private static let windowServer = process(11, at: "/System/Library/CoreServices/WindowServer")
    private static let firstMate = process(50, at: "/Applications/First Mate.app/Contents/MacOS/First Mate")

    private static let app = ActionTarget(app: notes, processes: [main])
    private static let appProcess = ActionTarget(process: main, of: notes)
    private static let macOS = ActionTarget(app: .macOS, processes: [windowServer])
    private static let essentialProcess = ActionTarget(process: windowServer, of: notes)
    private static let ownApp = ActionTarget(
        app: .application(bundlePath: "/Applications/First Mate.app"), processes: [firstMate]
    )
    private static let hostApp = ActionTarget(app: notes, processes: [main, firstMate])

    @Test(arguments: [
        (app, .quit, nil),
        (app, .forceQuit, nil),
        (app, .restart, nil),
        (app, .pause, nil),
        (app, .resume, nil),
        (appProcess, .quit, nil),
        (appProcess, .forceQuit, nil),
        (appProcess, .restart, .onlyAppsRestart),
        (appProcess, .pause, nil),
        (appProcess, .resume, nil),
        (macOS, .quit, .partOfMacOS),
        (essentialProcess, .quit, .partOfMacOS),
        (ownApp, .quit, nil),
        (ownApp, .forceQuit, .isFirstMate),
        (hostApp, .pause, .hostsFirstMate),
        (hostApp, .forceQuit, nil),
    ] as [(ActionTarget, ProcessAction, ActionRules.Refusal?)])
    func refusalDependsOnActionAndTarget(target: ActionTarget, action: ProcessAction, expected: ActionRules.Refusal?) {
        #expect(Self.rules.refusal(of: action, on: target) == expected)
    }

    @Test(arguments: [windowServer, firstMate])
    func essentialProgramsAndFirstMateAreNeverSignalled(spared: ProcessRecord) {
        #expect(Self.rules.reachable([Self.main, spared]).map(\.id) == [Self.main.id])
    }
}
