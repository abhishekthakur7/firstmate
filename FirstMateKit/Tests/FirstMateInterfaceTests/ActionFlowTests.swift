import AppKit
import FirstMateDesign
import FirstMateReadings
import SwiftUI
import Testing
@testable import FirstMateInterface

struct ActionFlowTests {
    private static let notes = AppIdentity.application(bundlePath: "/Applications/Notes.app")
    private static let main = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes")
    private static let helper = process(11, at: "/Applications/Notes.app/Contents/Helper")
    private static let tool = AppIdentity.tool(executablePath: "/usr/local/bin/node")
    private static let workers = [process(20, at: "/usr/local/bin/node"), process(21, at: "/usr/local/bin/node")]

    @Test(arguments: await [
        // Helpers can linger after the main program has quit.
        (ActionTarget(app: notes, processes: [main, helper]), [helper], false),
        (ActionTarget(app: notes, processes: [main, helper]), [main], true),
        // A tool has no main program, so each of its processes counts.
        (ActionTarget(app: tool, processes: workers), [workers[1]], true),
        (ActionTarget(app: tool, processes: workers), [], false),
    ] as [(ActionTarget, [ProcessRecord], Bool)])
    func stillRunningReportLastsOnlyWhileProgramRuns(
        target: ActionTarget, left: [ProcessRecord], isKept: Bool
    ) async {
        let mac = FakeMac(target.processes)
        let flow = mac.flow()
        flow.request(.quit, on: target, isCulprit: true)
        flow.carryOut(.quit, on: target)
        await finish(flow)

        mac.processes = left
        flow.dropOutdatedReports()

        #expect((flow.prompt?.target?.id == target.id) == isKept)
        #expect(flow.isAboutToQuitCulprit == isKept)
    }

    @Test func outdatedReportsLeaveQueueWithoutTakingOtherReports() async {
        let mail = Self.process(30, at: "/Applications/Mail.app/Contents/MacOS/Mail")
        let chess = Self.process(40, at: "/Applications/Chess.app/Contents/MacOS/Chess")
        let music = Self.process(50, at: "/Applications/Music.app/Contents/MacOS/Music")
        let targets = [Self.main, mail, chess, music].map { ActionTarget(process: $0, of: Self.notes) }
        // Chess has ended before it is asked, which makes its report one of another kind.
        let mac = FakeMac([Self.main, mail, music])
        let flow = mac.flow()
        for target in targets { flow.carryOut(.quit, on: target) }
        await finish(flow)

        // Two reports go out of date, so that at least one of them is waiting behind another prompt.
        mac.processes = [mail]
        flow.dropOutdatedReports()

        var reported: Set<ActionTarget.ID> = []
        while let target = flow.prompt?.target {
            reported.insert(target.id)
            flow.closePrompt()
        }
        #expect(reported == [targets[1].id, targets[2].id])
    }

    @Test func windowComingBackIntoViewDropsOutdatedReports() async {
        let notes = ActionTarget(app: Self.notes, processes: [Self.main])
        let mac = FakeMac(notes.processes)
        let flow = mac.flow()
        let window = CoveredWindow(contentRect: .zero, styleMask: [.titled], backing: .buffered, defer: true)
        let content = Color.clear.processActionDialogs(for: flow, theme: Themes.standard).tracksWindowVisibility()
        window.contentView = NSHostingView(rootView: content)
        flow.carryOut(.quit, on: notes)
        await finish(flow)
        // A second report, which stays true, waits behind the first.
        await flow.requestQuit(of: Self.tool)
        await layOut(window)

        mac.processes = []
        window.uncover()
        // SwiftUI takes a few turns of the run loop to tell the view.
        for _ in 0..<200 where flow.prompt?.target?.app == Self.notes { await layOut(window) }

        #expect(flow.prompt?.target?.app == Self.tool)
    }

    @Test func serverThatWorksAgainIsNotStoppedWithIdleOnes() async {
        let processes = [Self.process(60, at: "/usr/local/bin/node"), Self.process(61, at: "/usr/local/bin/node")]
        let servers = Self.servers(processes)
        var working: Set<ProcessIdentity> = []
        let flow = FakeMac(processes).flow()
        let request = StopRequest(
            scope: .idle(isStillIdle: { !working.contains($0.id) }), servers: servers.map(Self.idle)
        )
        flow.request(request)

        working = [processes[0].id]
        #expect(request.servers.map(\.id) == [processes[1].id])
        flow.carryOut(request)

        #expect(servers.map(flow.isStopping) == [false, true])
        await finish(flow)
    }

    @Test(arguments: [
        (3, 0..<1, "1 of 3 servers in shop is still running.", "Force stop 1 of 3 servers in shop?"),
        (3, 0..<2, "2 of 3 servers in shop are still running.", "Force stop 2 of 3 servers in shop?"),
        (3, 0..<3, "All 3 servers in shop are still running.", "Force stop all 3 servers in shop?"),
        (3, 0..<0, "All 3 servers in shop have already ended.", nil),
        // A project's only server is named, as one that is stopped by itself is.
        (1, 0..<1, "node in shop is still running.", "Force stop node in shop?"),
    ] as [(Int32, Range<Int>, String, String?)])
    func reportOnStoppedProjectCountsServersLeft(
        of count: Int32, left: Range<Int>, headline: String, question: String?
    ) async {
        let processes = (60..<60 + count).map { Self.process($0, at: "/usr/local/bin/node") }
        let mac = FakeMac(processes)
        let flow = mac.flow()
        flow.carryOut(StopRequest(scope: .project("shop"), servers: Self.servers(processes).map(Self.idle)))
        mac.processes = Array(processes[left])
        await finish(flow)

        guard case .report(let action, let target, let outcome) = flow.prompt else {
            Issue.record("Nothing was reported")
            return
        }
        let wording = ActionWording(voice: .plain)
        #expect(wording.headline(for: outcome, of: action, on: target) == headline)
        if let question { #expect(wording.question(for: .forceQuit, on: target) == question) }
    }

    @Test func repeatedRequestForOpenFilesOpensOneDialog() async {
        let notes = ActionTarget(app: Self.notes, processes: [Self.main])
        let flow = FakeMac(notes.processes).flow()

        flow.showOpenFiles(of: notes)
        #expect(flow.prompt?.showsOpenFiles(of: notes) == true)
        #expect(!hasReport(flow))
        flow.showOpenFiles(of: notes)
        await finishLooking(flow)
        flow.showOpenFiles(of: notes)

        flow.closePrompt()
        #expect(flow.prompt == nil)
    }

    @Test func openFilesReportOfCancelledRequestIsDropped() async {
        let notes = ActionTarget(app: Self.notes, processes: [Self.main])
        let tool = ActionTarget(app: Self.tool, processes: Self.workers)
        let flow = FakeMac(notes.processes + tool.processes).flow()

        flow.showOpenFiles(of: notes)
        flow.closePrompt()
        #expect(flow.prompt == nil)
        flow.showOpenFiles(of: tool)
        await finishLooking(flow)

        #expect(flow.prompt?.showsOpenFiles(of: tool) == true)
        flow.closePrompt()
        #expect(flow.prompt == nil)
    }

    @Test func onlyReportsOutlastPopover() async {
        let notes = ActionTarget(app: Self.notes, processes: [Self.main])
        let main = ActionTarget(process: Self.main, of: Self.notes)
        let flow = FakeMac(notes.processes).flow()
        flow.showOpenFiles(of: notes)
        await flow.requestQuit(of: Self.tool)
        flow.showOpenFiles(of: main)
        flow.request(.quit, on: notes)

        flow.dropAllButReports()

        #expect(flow.prompt?.target?.app == Self.tool)
        flow.closePrompt()
        #expect(flow.prompt == nil)
    }

    private static func idle(_ server: DevServer) -> ServerStatus {
        ServerStatus(
            server: server, projectName: "shop", subfolder: nil, processor: .unavailable(.sourceNotReady),
            memory: .unavailable(.sourceNotReady), activity: .idle(since: .distantPast, isExact: true)
        )
    }

    private static func servers(_ processes: [ProcessRecord]) -> [DevServer] {
        let listening = processes.map { process in
            ListeningProcess(
                process: process, ports: [UInt16(3000 + process.id.pid)], folder: "/Users/me/shop",
                command: ServerCommand(arguments: [])
            )
        }
        return ProjectSurvey(home: "/Users/me") { _ in false }.projects(of: listening, among: processes)
            .flatMap(\.servers)
    }

    private func hasReport(_ flow: ActionFlow) -> Bool {
        if case .openFiles(_, .some) = flow.prompt { true } else { false }
    }

    private func finishLooking(_ flow: ActionFlow) async {
        while !hasReport(flow) { await Task.yield() }
    }

    /// SwiftUI updates a view that is on no screen when asked to lay it out.
    private func layOut(_ window: NSWindow) async {
        window.contentView?.layoutSubtreeIfNeeded()
        try? await Task.sleep(for: .milliseconds(2))
    }

    private func finish(_ flow: ActionFlow) async {
        while !flow.underway.isEmpty { await Task.yield() }
    }

    private static func process(_ pid: Int32, at path: String) -> ProcessRecord {
        ProcessRecord(
            id: ProcessIdentity(pid: pid, startedAt: .distantPast), parent: 1, responsible: nil, coalition: nil,
            name: String(path.split(separator: "/").last ?? ""), executablePath: path
        )
    }
}

/// Never ordered on screen. It only says whether it could be seen.
private final class CoveredWindow: NSWindow {
    private var isCovered = true

    override var occlusionState: NSWindow.OcclusionState { isCovered ? [] : .visible }

    func uncover() {
        isCovered = false
        NotificationCenter.default.post(name: Self.didChangeOcclusionStateNotification, object: self)
    }
}

/// Its programs ignore Quit, so they end only when a test takes them away.
private final class FakeMac: ProcessControl, PauseJournal {
    private nonisolated struct Lister: ProcessLister {
        let mac: FakeMac
        func runningProcesses() async -> [ProcessRecord] { await mac.processes }
    }

    private nonisolated struct NoOpenFiles: OpenFilesLookup {
        func openFiles(of process: ProcessIdentity) -> OpenFilesAnswer { .ended }
    }

    var processes: [ProcessRecord]

    init(_ processes: [ProcessRecord]) {
        self.processes = processes
    }

    func flow() -> ActionFlow {
        let actions = ProcessActions(
            rules: ActionRules(ownPID: 50), lister: Lister(mac: self), control: self, journal: self, exitTimeout: .zero
        )
        let openFiles = OpenFilesSurvey(lister: Lister(mac: self), lookup: NoOpenFiles())
        return ActionFlow(actions: actions, openFiles: openFiles)
    }

    func state(of process: ProcessIdentity) -> ProcessState {
        processes.contains { $0.id == process } ? .running : .ended
    }

    func send(_ signal: ProcessSignal, to process: ProcessIdentity) -> SignalDelivery { .delivered }
    func askToQuit(_ process: ProcessIdentity) -> Bool { true }
    func openApp(at bundlePath: String) async -> Bool { true }
    func read() -> Set<ProcessIdentity> { [] }
    func write(_ paused: Set<ProcessIdentity>) {}
}
