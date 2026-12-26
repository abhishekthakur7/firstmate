import Testing
@testable import FirstMateReadings

@Suite struct ActionRulesTests {
    private let rules = ActionRules(ownPID: 50)
    private let app = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")

    @Test func anOrdinaryAppAllowsEverythingAndItsProcessesAllButRestart() {
        let actions: [ProcessAction] = [.quit, .forceQuit, .restart, .pause, .resume]
        #expect(actions.allSatisfy { rules.refusal(of: $0, on: ActionTarget(app: app, processes: [main])) == nil })
        let single = ActionTarget(process: main, of: app)
        #expect(actions.filter { rules.refusal(of: $0, on: single) != nil } == [.restart])
    }

    @Test func macOSIsOffLimitsEvenInsideAnApp() {
        let server = process(11, at: "/System/Library/CoreServices/WindowServer")
        #expect(rules.refusal(of: .quit, on: ActionTarget(app: .macOS, processes: [server])) == .partOfMacOS)
        #expect(rules.refusal(of: .quit, on: ActionTarget(process: server, of: app)) == .partOfMacOS)
        #expect(rules.reachable([main, server]).map(\.id) == [main.id])
    }

    @Test func firstMateCanOnlyBeQuitAndItsHostCannotBePaused() {
        let firstMate = process(50, at: "/Applications/First Mate.app/Contents/MacOS/First Mate")
        let own = ActionTarget(app: .application(bundlePath: "/Applications/First Mate.app"), processes: [firstMate])
        #expect(rules.refusal(of: .quit, on: own) == nil)
        #expect(rules.refusal(of: .forceQuit, on: own) == .isFirstMate)
        let host = ActionTarget(app: app, processes: [main, firstMate])
        #expect(rules.refusal(of: .pause, on: host) == .hostsFirstMate)
        #expect(rules.refusal(of: .forceQuit, on: host) == nil)
        #expect(rules.reachable(host.processes).map(\.id) == [main.id])
    }
}
