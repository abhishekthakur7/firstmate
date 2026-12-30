import Testing
@testable import FirstMateReadings

@MainActor
struct ProcessActionsTests {
    private let app = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private let helper = process(11, at: "/Applications/Notes.app/Contents/Helper", parent: 10)

    @Test func pausingIsUndoneInReverseBeforeQuitting() async {
        // The helper is listed first, so that listing order alone cannot put its parent first.
        let mac = FakeMac([helper, main])
        let actions = mac.actions()
        let target = ActionTarget(app: app, processes: [main, helper])

        #expect(await actions.perform(.pause, on: target) == .completed)
        #expect(actions.isPaused(target))
        #expect(mac.journal == [main.id, helper.id])
        #expect(await actions.perform(.quit, on: target) == .completed)
        #expect(mac.steps == ["pause 10", "pause 11", "resume 11", "resume 10", "ask 10"])
        #expect(mac.journal.isEmpty)
    }

    @Test func pausedProcessesNeverOutliveFirstMate() async {
        let mac = FakeMac([main, helper])
        let target = ActionTarget(app: app, processes: [main, helper])
        let crashed = mac.actions()
        _ = await crashed.perform(.pause, on: target)

        let relaunched = mac.actions()
        #expect(mac.paused.isEmpty)
        _ = await relaunched.perform(.pause, on: target)
        relaunched.close()
        #expect(mac.paused.isEmpty && mac.journal.isEmpty)
        #expect(await relaunched.perform(.pause, on: target) != .completed)
        #expect(mac.paused.isEmpty)
    }

    @Test func refusedActionTouchesNothing() async {
        // Not one of the essential programs, which are spared even without a refusal.
        let service = process(12, at: "/usr/libexec/sharingd")
        let mac = FakeMac([service])
        let outcome = await mac.actions().perform(.forceQuit, on: ActionTarget(app: .macOS, processes: [service]))
        #expect(outcome == .refused(.partOfMacOS))
        #expect(mac.steps.isEmpty)
    }

    @Test func forbiddenProcessesAreNeverReportedAsDone() async {
        let mac = FakeMac([main, helper])
        let target = ActionTarget(app: app, processes: [main, helper])
        mac.forbidden = [helper.id]
        #expect(await mac.actions().perform(.forceQuit, on: target) == .partlyPermitted(untouched: 1))
        let single = ActionTarget(process: helper, of: app)
        let actions = mac.actions()
        #expect(await actions.perform(.pause, on: single) == .notPermitted)
        #expect(!actions.isPaused(single))
    }

    @Test func restartingOpensTheAppOnlyOnceItHasQuit() async {
        let mac = FakeMac([main])
        let target = ActionTarget(app: app, processes: [main])
        mac.ignoresQuit = true
        #expect(await mac.actions().perform(.restart, on: target) == .stillRunning)
        mac.ignoresQuit = false
        #expect(await mac.actions().perform(.restart, on: target) == .completed)
        #expect(mac.steps == ["ask 10", "ask 10", "open /Applications/Notes.app"])
    }

    @Test func stoppingServersEndsEveryProcessOfThem() async {
        let node = process(20, at: "/usr/local/bin/node")
        // A server can start a windowed program, the only one of its processes that has a Quit command.
        let window = process(21, at: "/Projects/shop/Electron.app/Contents/MacOS/Electron", parent: 20)
        let other = process(30, at: "/usr/local/bin/node")
        let mac = FakeMac([node, window, other])
        let target = ActionTarget(servers: [server(node, window), server(other)], name: "shop")

        #expect(await mac.actions().perform(.quit, on: target) == .completed)
        #expect(mac.processes.isEmpty)
    }

    @Test func pausingWhatIsAlreadyPausedCountsAsPausingIt() async {
        let mac = FakeMac([main, helper])
        let actions = mac.actions()
        let target = ActionTarget(app: app, processes: [main, helper])
        _ = await actions.perform(.pause, on: ActionTarget(process: main, of: app))
        _ = await actions.perform(.pause, on: ActionTarget(process: helper, of: app))

        #expect(await actions.perform(.pause, on: target) == .completed)
        #expect(actions.isPaused(target))
        #expect(await actions.perform(.resume, on: target) == .completed)
        #expect(mac.paused.isEmpty)

        // Stopped by someone else, as with Ctrl-Z in a terminal.
        mac.paused = [main.id]
        #expect(await actions.perform(.pause, on: target) == .completed)
        #expect(mac.journal == [main.id, helper.id])
        actions.close()
        #expect(mac.paused.isEmpty)
    }

    @Test func onlyAppsThatQuittingWouldResumeCountAsPaused() async {
        let ended = process(20, at: "/usr/local/bin/node")
        let resumed = process(30, at: "/Applications/Safari.app/Contents/MacOS/Safari")
        let running = process(40, at: "/Applications/Mail.app/Contents/MacOS/Mail")
        let mac = FakeMac([main, helper, ended, resumed, running])
        let actions = mac.actions()
        for process in [helper, ended, resumed] {
            _ = await actions.perform(.pause, on: ActionTarget(process: process, of: app))
        }
        mac.processes.removeAll { $0.id == ended.id }
        mac.paused.remove(resumed.id)

        #expect(await actions.appsWithPausedProcesses().map(\.app) == [app])
    }

    private func server(_ main: ProcessRecord, _ children: ProcessRecord...) -> DevServer {
        let listening = ListeningProcess(
            process: main, ports: [3000], folder: "/Projects/shop", command: ServerCommand(arguments: [])
        )
        return DevServer(listening, processes: [main] + children)
    }
}

@MainActor
private final class FakeMac: ProcessControl, PauseJournal {
    private struct Lister: ProcessLister {
        let mac: FakeMac
        func runningProcesses() async -> [ProcessRecord] { await mac.processes }
    }

    var processes: [ProcessRecord]
    var paused: Set<ProcessIdentity> = []
    var forbidden: Set<ProcessIdentity> = []
    var ignoresQuit = false
    var steps: [String] = []
    var journal: Set<ProcessIdentity> = []

    init(_ processes: [ProcessRecord]) {
        self.processes = processes
    }

    func actions() -> ProcessActions {
        ProcessActions(
            rules: ActionRules(ownPID: 50),
            lister: Lister(mac: self),
            control: self,
            journal: self,
            exitTimeout: .zero
        )
    }

    func state(of process: ProcessIdentity) -> ProcessState {
        guard processes.contains(where: { $0.id == process }) else { return .ended }
        return paused.contains(process) ? .paused : .running
    }

    func send(_ signal: ProcessSignal, to process: ProcessIdentity) -> SignalDelivery {
        if forbidden.contains(process) { return .notPermitted }
        steps.append("\(signal) \(process.pid)")
        switch signal {
        case .terminate, .kill: processes.removeAll { $0.id == process }
        case .pause: paused.insert(process)
        case .resume: paused.remove(process)
        }
        return .delivered
    }

    func askToQuit(_ process: ProcessIdentity) -> Bool {
        // Only a program in an app bundle has a Quit command.
        let bundled = processes.contains { $0.id == process && $0.executablePath.contains(".app/Contents/MacOS/") }
        guard bundled else { return false }
        steps.append("ask \(process.pid)")
        if !ignoresQuit { processes.removeAll { $0.id == process } }
        return true
    }

    func openApp(at bundlePath: String) async -> Bool {
        steps.append("open \(bundlePath)")
        return true
    }

    func read() -> Set<ProcessIdentity> { journal }
    func write(_ paused: Set<ProcessIdentity>) { journal = paused }
}
