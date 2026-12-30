import FirstMateReadings
import Foundation
import Observation

/// Asks the user to confirm an action on an app or process, carries it out, and reports back when it did not
/// fully work.
///
/// It also shows what an app or process has open: a window can hold one dialog at a time, so one place has to
/// decide which.
@Observable
public final class ActionFlow {
    enum Prompt {
        case confirm(ProcessAction, ActionTarget)
        case stop(StopRequest)
        case report(ProcessAction, ActionTarget, ActionOutcome)
        /// Without a report while First Mate is still looking.
        case openFiles(ActionTarget, OpenFilesReport?)

        var target: ActionTarget? {
            switch self {
            case .confirm(_, let target), .report(_, let target, _): target
            case .stop, .openFiles: nil
            }
        }

        var isReport: Bool {
            if case .report = self { true } else { false }
        }

        func showsOpenFiles(of target: ActionTarget) -> Bool {
            if case .openFiles(let shown, _) = self { shown.id == target.id } else { false }
        }
    }

    let actions: ProcessActions
    private let openFiles: OpenFilesSurvey
    private(set) var prompt: Prompt?
    private(set) var underway: [ActionTarget.ID: ProcessAction] = [:]
    /// The app behind the Mac's trouble, once the user has chosen to quit it.
    private var culprit: ActionTarget.ID?
    /// Whether the pointer is on a button that quits the culprit.
    var isPointerOnCulprit = false
    /// When a culprit last quit at the user's request.
    private(set) var culpritQuitDate: Date?
    /// Prompts that came up while another one was open.
    private var queue: [Prompt] = []

    public init(actions: ProcessActions, openFiles: OpenFilesSurvey) {
        self.actions = actions
        self.openFiles = openFiles
    }

    func isAllowed(_ action: ProcessAction, on target: ActionTarget) -> Bool {
        underway[target.id] == nil && actions.rules.refusal(of: action, on: target) == nil
    }

    /// Whether an action is underway that can bring another app to the front.
    var canSwitchApps: Bool {
        underway.values.contains { action in
            switch action {
            case .quit, .forceQuit, .restart: true
            case .pause, .resume: false
            }
        }
    }

    /// True from the moment the pointer is on Quit until the culprit has quit or the user has cancelled.
    var isAboutToQuitCulprit: Bool {
        guard let culprit else { return isPointerOnCulprit }
        return isPointerOnCulprit || underway[culprit] != nil || prompt?.target?.id == culprit
    }

    /// - Parameter isCulprit: Whether the app is behind the trouble the Mac is in.
    func request(_ action: ProcessAction, on target: ActionTarget, isCulprit: Bool = false) {
        if isCulprit {
            culprit = target.id
        } else if prompt?.target?.id != target.id {
            culprit = nil
        }
        if action.needsConfirmation {
            prompt = .confirm(action, target)
        } else {
            carryOut(action, on: target)
        }
    }

    /// For an app that an alert named some time ago, and that may have ended since.
    public func requestQuit(of app: AppIdentity) async {
        let target = await actions.target(for: app)
        if target.processes.isEmpty {
            show(.report(.quit, target, .alreadyEnded))
        } else if let refusal = actions.rules.refusal(of: .quit, on: target) {
            show(.report(.quit, target, .refused(refusal)))
        } else {
            request(.quit, on: target, isCulprit: true)
        }
    }

    func carryOut(_ action: ProcessAction, on target: ActionTarget) {
        closePrompt()
        start(action, on: target)
    }

    func request(_ stop: StopRequest) {
        prompt = .stop(stop)
    }

    func carryOut(_ stop: StopRequest) {
        closePrompt()
        for target in stop.targets { start(.quit, on: target) }
    }

    /// Also true while the server is stopped together with others.
    func isStopping(_ server: DevServer) -> Bool {
        underway.keys.contains { if case .servers(let servers) = $0 { servers.contains(server.id) } else { false } }
    }

    func showOpenFiles(of target: ActionTarget) {
        let isShown = prompt?.showsOpenFiles(of: target) == true || queue.contains { $0.showsOpenFiles(of: target) }
        guard !isShown else { return }
        show(.openFiles(target, nil))
        look(atOpenFilesOf: target)
    }

    func lookAgain(atOpenFilesOf target: ActionTarget) {
        prompt = .openFiles(target, nil)
        look(atOpenFilesOf: target)
    }

    private func look(atOpenFilesOf target: ActionTarget) {
        Task {
            let report = await openFiles.report(on: target)
            // The user may have closed the dialog meanwhile.
            if prompt?.showsOpenFiles(of: target) == true {
                prompt = .openFiles(target, report)
            } else if let index = queue.firstIndex(where: { $0.showsOpenFiles(of: target) }) {
                queue[index] = .openFiles(target, report)
            }
        }
    }

    func closePrompt() {
        prompt = queue.isEmpty ? nil : queue.removeFirst()
    }

    /// For when the window goes away. A question makes no sense out of the moment it was asked in, but a report
    /// still says what happened.
    func dropAllButReports() {
        queue.removeAll { !$0.isReport }
        if let prompt, !prompt.isReport { closePrompt() }
    }

    /// A report can arrive with nobody there to see it, and wait until what it says has stopped being true. One that
    /// offers to force quit would then reach whatever has since been opened in the app's place.
    func dropOutdatedReports() {
        queue.removeAll(where: isOutdated)
        if let prompt, isOutdated(prompt) { closePrompt() }
    }

    private func isOutdated(_ prompt: Prompt) -> Bool {
        if case .report(_, let target, .stillRunning) = prompt { actions.hasEnded(target) } else { false }
    }

    private func start(_ action: ProcessAction, on target: ActionTarget) {
        guard underway[target.id] == nil else { return }
        underway[target.id] = action
        Task {
            let outcome = await actions.perform(action, on: target)
            underway[target.id] = nil
            if outcome == .completed, culprit == target.id, action == .quit || action == .forceQuit {
                culprit = nil
                culpritQuitDate = .now
            }
            if outcome != .completed { show(.report(action, actions.subjectOfReport(on: target), outcome)) }
        }
    }

    private func show(_ next: Prompt) {
        if prompt == nil { prompt = next } else { queue.append(next) }
    }
}
