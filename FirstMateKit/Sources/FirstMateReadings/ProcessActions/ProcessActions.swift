import Observation

@MainActor
@Observable
public final class ProcessActions {
    public private(set) var pausedProcesses: Set<ProcessIdentity>
    private var pausedApps: Set<AppIdentity> = []

    public let rules: ActionRules
    private let lister: any ProcessLister
    private let control: any ProcessControl
    private let journal: any PauseJournal
    private let exitTimeout: Duration
    private var isClosing = false

    /// Also resumes whatever an earlier run of First Mate left paused in a crash.
    public init(
        rules: ActionRules,
        lister: any ProcessLister,
        control: any ProcessControl,
        journal: any PauseJournal,
        exitTimeout: Duration = .seconds(12)
    ) {
        self.rules = rules
        self.lister = lister
        self.control = control
        self.journal = journal
        self.exitTimeout = exitTimeout
        pausedProcesses = journal.read()
        resumePausedProcesses()
    }

    public func isPaused(_ target: ActionTarget) -> Bool {
        let hasPaused = target.processes.contains { pausedProcesses.contains($0.id) }
        return hasPaused && (!target.isWholeApp || pausedApps.contains(target.app))
    }

    /// The apps that `close` would resume, in whole or in part. Leaves out what has ended or been resumed by others.
    public func appsWithPausedProcesses() async -> [ActionTarget] {
        let census = await census()
        return census.apps(owning: pausedProcesses.filter { control.state(of: $0) == .paused })
            .map { ActionTarget(app: $0, processes: census.processes(of: $0)) }
    }

    /// Whether the target can no longer be said to be running. An app's helpers can linger after it has quit, so
    /// where there is a main program, only that counts.
    public func hasEnded(_ target: ActionTarget) -> Bool {
        let main = target.frontProcesses
        return (main.isEmpty ? target.processes : main).allSatisfy { control.state(of: $0.id) == .ended }
    }

    /// Processes asked to end together end one by one, so a report is about those that are left, or about all of
    /// them once none is. What a follow-up offers to end is then what it names.
    public func subjectOfReport(on target: ActionTarget) -> ActionTarget {
        let left = target.processes.filter { control.state(of: $0.id) != .ended }
        guard left.isEmpty else { return target.replacingProcesses(with: left) }
        return target.isServer ? target.replacingProcesses(with: target.servers.flatMap(\.processes)) : target
    }

    /// Has no processes when the app is not running.
    public func target(for app: AppIdentity) async -> ActionTarget {
        ActionTarget(app: app, processes: await census().processes(of: app))
    }

    public func perform(_ action: ProcessAction, on target: ActionTarget) async -> ActionOutcome {
        let target = target.current(in: await census())
        guard !target.processes.isEmpty else { return .alreadyEnded }
        if let refusal = rules.refusal(of: action, on: target) { return .refused(refusal) }
        switch action {
        case .quit: return await quit(target)
        case .forceQuit: return await end(target, with: .kill)
        case .restart: return await restart(target)
        case .pause: return await pause(target)
        case .resume: return resume(target)
        }
    }

    /// Resumes everything that is paused, and pauses nothing from here on. Call before First Mate quits.
    public func close() {
        isClosing = true
        resumePausedProcesses()
    }

    private func census() async -> AppCensus {
        AppCensus(date: .now, processes: await lister.runningProcesses())
    }

    // MARK: Ending

    private func quit(_ target: ActionTarget) async -> ActionOutcome {
        // Servers are programs of their own. A window that one of them opened takes a Quit command, but quitting
        // it ends none of the others.
        if target.isServer { return await end(target, with: .terminate) }
        // A paused app cannot respond to Quit.
        resumeAllProcesses(of: target)
        let asked = target.frontProcesses.filter { control.askToQuit($0.id) }
        guard asked.isEmpty else { return await haveEnded(asked) ? .completed : .stillRunning }
        return await end(target, with: .terminate)
    }

    private func end(_ target: ActionTarget, with signal: ProcessSignal) async -> ActionOutcome {
        resumeAllProcesses(of: target)
        // Parents go first, so that none is left to start its children again.
        let deliveries = Self.parentsFirst(rules.reachable(target.processes)).map { process in
            (process, control.send(signal, to: process.id))
        }
        let signalled = deliveries.filter { $0.1 == .delivered }.map(\.0)
        let untouched = deliveries.filter { $0.1 == .notPermitted }.map(\.0)
        if signalled.isEmpty { return untouched.isEmpty ? .alreadyEnded : .notPermitted }
        guard await haveEnded(signalled) else { return .stillRunning }
        let left = untouched.count { control.state(of: $0.id) != .ended }
        return left == 0 ? .completed : .partlyPermitted(untouched: left)
    }

    private func restart(_ target: ActionTarget) async -> ActionOutcome {
        guard case .application(let bundlePath) = target.app else { return .refused(.onlyAppsRestart) }
        let outcome = await quit(target)
        switch outcome {
        case .completed, .alreadyEnded, .partlyPermitted:
            return await control.openApp(at: bundlePath) ? .completed : .closedButNotReopened
        default:
            return outcome
        }
    }

    private func haveEnded(_ processes: [ProcessRecord]) async -> Bool {
        let deadline = ContinuousClock.now + exitTimeout
        while processes.contains(where: { control.state(of: $0.id) != .ended }) {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(100))
        }
        return true
    }

    // MARK: Pausing

    private func pause(_ target: ActionTarget) async -> ActionOutcome {
        var target = target
        var signalled: Set<ProcessIdentity> = []
        var untouched: Set<ProcessIdentity> = []
        // An app can start a helper while it is being paused, so repeat until there is nothing new.
        for _ in 0..<4 where !isClosing {
            // Those already stopped are included: whoever stopped them, they are now First Mate's to resume.
            let found = rules.reachable(target.processes).filter {
                !signalled.contains($0.id) && !untouched.contains($0.id) && control.state(of: $0.id) != .ended
            }
            if found.isEmpty { break }
            // Saved before any signal is sent, so that a crash halfway leaves nothing paused for good.
            updatePausedProcesses(to: pausedProcesses.union(found.map(\.id)))
            for process in Self.parentsFirst(found) {
                switch control.send(.pause, to: process.id) {
                case .delivered: signalled.insert(process.id)
                case .notPermitted: untouched.insert(process.id)
                case .ended: break
                }
            }
            updatePausedProcesses(to: pausedProcesses.subtracting(found.map(\.id)).union(signalled))
            target = target.current(in: await census())
        }
        if signalled.isEmpty { return untouched.isEmpty ? .alreadyEnded : .notPermitted }
        if target.isWholeApp { pausedApps.insert(target.app) }
        return untouched.isEmpty ? .completed : .partlyPermitted(untouched: untouched.count)
    }

    private func resume(_ target: ActionTarget) -> ActionOutcome {
        let paused = target.processes.filter { pausedProcesses.contains($0.id) }
        let deliveries = Self.parentsFirst(paused).reversed().map { control.send(.resume, to: $0.id) }
        updatePausedProcesses(to: pausedProcesses.subtracting(paused.map(\.id)))
        if target.isWholeApp { pausedApps.remove(target.app) }
        return deliveries.contains(.delivered) ? .completed : .alreadyEnded
    }

    /// Resumes every paused process of the target, including those that First Mate did not pause.
    private func resumeAllProcesses(of target: ActionTarget) {
        let paused = rules.reachable(target.processes).filter { control.state(of: $0.id) == .paused }
        for process in Self.parentsFirst(paused).reversed() { _ = control.send(.resume, to: process.id) }
        updatePausedProcesses(to: pausedProcesses.subtracting(target.processes.map(\.id)))
        if target.isWholeApp { pausedApps.remove(target.app) }
    }

    private func resumePausedProcesses() {
        // Children start after their parents, so this resumes them first.
        for process in pausedProcesses.sorted(by: { $0.startedAt > $1.startedAt }) {
            _ = control.send(.resume, to: process)
        }
        pausedApps = []
        updatePausedProcesses(to: [])
    }

    private func updatePausedProcesses(to paused: Set<ProcessIdentity>) {
        guard paused != pausedProcesses else { return }
        pausedProcesses = paused
        journal.write(paused)
    }

    /// Processes must be paused in this order. A shell that sees its child pause first moves the child to the
    /// background, where it stays after both resume.
    private static func parentsFirst(_ processes: [ProcessRecord]) -> [ProcessRecord] {
        let parents = processes.byPID.mapValues(\.parent)
        func depth(of process: ProcessRecord) -> Int {
            var depth = 0
            var parent = process.parent
            while depth < processes.count, let next = parents[parent] {
                depth += 1
                parent = next
            }
            return depth
        }
        return processes.map { (depth(of: $0), $0) }.sorted { $0.0 < $1.0 }.map(\.1)
    }
}
