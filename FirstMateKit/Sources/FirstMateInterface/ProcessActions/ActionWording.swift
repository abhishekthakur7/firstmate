import FirstMateDesign
import FirstMateReadings

struct ActionWording {
    let voice: Voice

    var hint: String {
        "Quit asks an app to close, so it can offer to save, and ends a tool. "
            + "Force Quit ends either at once, without saving. "
            + "Restart opens an app again. Pause freezes it in place."
    }

    /// Servers are stopped, not quit.
    func title(of action: ProcessAction, on target: ActionTarget) -> String {
        switch action {
        case .quit where target.serverCounts != nil: "Stop"
        case .forceQuit where target.serverCounts != nil: "Force Stop"
        default: action.title
        }
    }

    // MARK: Confirmation

    func question(for action: ProcessAction, on target: ActionTarget) -> String {
        let title = title(of: action, on: target)
        return "\(title.prefix(1) + title.dropFirst().lowercased()) \(subject(target, every: "all"))?"
    }

    func points(for action: ProcessAction, on target: ActionTarget) -> [Dialog.Point] {
        guard voice == .plain else { return [] }
        let closes = Dialog.Point(symbol: "xmark", text: closing(target))
        return switch action {
        case .quit where target.hasMainProgram:
            [closes, .init(symbol: "checkmark", text: "It can still ask you to save things")]
        case .quit: [closes, .init(symbol: "exclamationmark.triangle", text: "Unsaved work may be lost")]
        case .restart: [closes, .init(symbol: "arrow.clockwise", text: "Opens again once it has closed")]
        case .pause: [
            .init(symbol: "pause", text: "It freezes in place and stops using the processor"),
            .init(symbol: "square.stack.3d.up", text: "Its memory stays in use"),
            .init(symbol: "arrow.clockwise", text: "It resumes when you say so, or when First Mate quits"),
        ]
        case .forceQuit, .resume: []
        }
    }

    func explanation(of action: ProcessAction, on target: ActionTarget) -> String {
        switch action {
        case .quit:
            voice.pick(
                plain: "If it does not respond, you can force quit it, but then anything unsaved will be lost.",
                terse: closing(target) + " " + saving(target)
            )
        case .forceQuit:
            voice.pick(
                plain: "\(everything(in: target)) will stop at once, and unsaved changes will be lost.",
                terse: "\(everything(in: target)) will stop at once. Unsaved changes will be lost."
            )
        case .restart:
            voice.pick(
                plain: (target.hasMainProgram
                    ? "If it asks about unsaved work, answer within a few seconds, or First Mate will not "
                        + "open it again."
                    : "Unsaved work may be lost.")
                    + " Its windows may not all come back.",
                terse: closing(target) + " " + saving(target)
                    + " It will open again if it closes within a few seconds, but its windows may not all come back."
            )
        case .pause:
            voice.pick(
                plain: "Its windows will not respond while it is paused.",
                terse: "It will freeze and use no processor time, but keep its memory. Its windows won’t respond "
                    + "until you resume it. Paused apps also resume when First Mate quits."
            )
        case .resume: ""
        }
    }

    /// A quit reaches an app's main program. Its helpers usually follow, but a tool it started may stay.
    private func closing(_ target: ActionTarget) -> String {
        let count = target.processes.count
        guard target.hasMainProgram else {
            return count == 1
                ? voice.pick(plain: "Asks this process to end", terse: "This process will be asked to end.")
                : voice.pick(
                    plain: "Asks all \(count) processes to end", terse: "All \(count) processes will be asked to end."
                )
        }
        if count == 1 { return voice.pick(plain: "Closes the app", terse: "The app will close.") }
        return voice.pick(
            plain: "Closes the app, and normally all \(count) of its processes",
            terse: "The app will close, and normally all \(count) of its processes with it."
        )
    }

    private func saving(_ target: ActionTarget) -> String {
        target.hasMainProgram ? "It can ask you to save first." : "Unsaved work may be lost."
    }

    private func everything(in target: ActionTarget) -> String {
        let count = target.processes.count
        if let servers = target.serverCounts {
            if count == 1 { return "The server" }
            return servers.left == 1 ? "The server’s \(count) processes" : "The servers’ \(count) processes"
        }
        guard target.hasMainProgram else { return count == 1 ? "This process" : "All \(count) processes" }
        return count == 1 ? "The app" : "The app and its \(count) processes"
    }

    // MARK: Report

    func headline(for outcome: ActionOutcome, of action: ProcessAction, on target: ActionTarget) -> String {
        let name = target.name
        let isOne = isOne(target)
        return switch outcome {
        case .completed: "\(name) is done."
        case .stillRunning: "\(subject(target, every: "All")) \(isOne ? "is" : "are") still running."
        case .alreadyEnded: "\(subject(target, every: "All")) \(isOne ? "has" : "have") already ended."
        case .refused, .notPermitted:
            "First Mate can’t \(title(of: action, on: target).lowercased()) \(subject(target, every: "the"))."
        case .partlyPermitted where target.serverCounts != nil:
            "First Mate can’t fully stop \(subject(target, every: "the"))."
        case .partlyPermitted: "Part of \(name) is still running."
        case .closedButNotReopened: "\(name) closed but did not open again."
        }
    }

    func explanation(for outcome: ActionOutcome, of action: ProcessAction, on target: ActionTarget) -> String {
        let isOne = isOne(target)
        return switch outcome {
        case .completed: ""
        case .stillRunning where action == .forceQuit:
            isOne
                ? "macOS has not ended it yet. It may be waiting for a disk or a device."
                : "macOS has not ended them yet. They may be waiting for a disk or a device."
        case .stillRunning where action == .restart:
            (target.hasMainProgram
                ? "It may be waiting for you to save something." : "It may be finishing something first.")
                + " First Mate has stopped waiting, so if it closes now, you will have to open it again yourself."
        case .stillRunning where !target.hasMainProgram:
            isOne
                ? "It was asked to stop and has not done so yet. It may be finishing something first."
                : "They were asked to stop and have not done so yet. They may be finishing something first."
        case .stillRunning:
            "It may be waiting for you to save something, or it may not be responding."
        case .alreadyEnded: "There was nothing left to \(title(of: action, on: target).lowercased())."
        case .refused(.partOfMacOS) where target.serverCounts != nil:
            "Stopping \(isOne ? "it" : "them") would also end a part of macOS that your Mac needs to keep running."
        case .refused(.partOfMacOS): "It is part of macOS, and your Mac needs it to keep running."
        case .refused(.isFirstMate): "That would stop First Mate itself. You can quit First Mate instead."
        case .refused(.hostsFirstMate): "First Mate was started by it and would freeze too."
        case .refused(.onlyAppsRestart): "Only apps can be opened again after they close."
        case .notPermitted:
            (isOne ? "It belongs" : "They belong")
                + " to the system or to another user, and macOS does not let First Mate touch "
                + (isOne ? "it. " : "them. ")
                + "Nothing was changed."
        case .partlyPermitted(let count):
            (count == 1 ? "1 process belongs" : "\(count) processes belong")
                + " to the system or to another user, and macOS does not let First Mate touch "
                + (count == 1 ? "it." : "them.")
        case .closedButNotReopened: "macOS could not open it. Try opening it from the Finder."
        }
    }

    // MARK: Servers

    private func isOne(_ target: ActionTarget) -> Bool { (target.serverCounts?.left ?? 1) == 1 }

    /// - Parameter every: Goes before the number when none of several servers has ended. After “can’t”, “all” could
    ///   mean that some of them can be stopped.
    private func subject(_ target: ActionTarget, every: String) -> String {
        guard let servers = target.serverCounts, servers.total > 1 else { return target.name }
        let count = servers.left == servers.total ? every : "\(servers.left) of"
        return "\(count) \(servers.total) servers in \(target.name)"
    }
}
