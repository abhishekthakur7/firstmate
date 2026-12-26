import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension ActionFlow {
    /// Without a target the commands are still listed, but disabled.
    func commands(for target: ActionTarget?, isUnresponsive: Bool) -> [TableCommand] {
        // Pausing makes an app unresponsive too, but Quit resumes it first and then works.
        let needsForce = isUnresponsive && target.flatMap(badge) == nil
        return [
            quitCommand(for: target, isQuick: !needsForce),
            command(
                .forceQuit, on: target, shortcut: .init(.delete, modifiers: .option), isDestructive: true,
                isQuick: needsForce
            ),
            command(.restart, on: target),
            command(target.map(actions.isPaused) == true ? .resume : .pause, on: target),
        ]
    }

    func quitCommand(for target: ActionTarget?, isCulprit: Bool = false, isQuick: Bool = true) -> TableCommand {
        command(.quit, on: target, isCulprit: isCulprit, shortcut: .init(.delete, modifiers: []), isQuick: isQuick)
    }

    func badge(for target: ActionTarget) -> String? {
        switch underway[target.id] {
        case .quit, .forceQuit: return "Quitting…"
        case .restart: return "Restarting…"
        case .pause, .resume, nil: break
        }
        if actions.isPaused(target) { return "Paused" }
        let paused = target.processes.count { actions.pausedProcesses.contains($0.id) }
        return paused > 0 ? "\(paused) paused" : nil
    }

    private func command(
        _ action: ProcessAction,
        on target: ActionTarget?,
        isCulprit: Bool = false,
        shortcut: KeyboardShortcut? = nil,
        isDestructive: Bool = false,
        isQuick: Bool = false
    ) -> TableCommand {
        TableCommand(
            title: action.title,
            symbol: action.symbol,
            shortcut: shortcut,
            isDestructive: isDestructive,
            isQuick: isQuick,
            needsConfirmation: action.needsConfirmation,
            isEnabled: target.map { isAllowed(action, on: $0) } ?? false
        ) { [weak self] in
            if let target { self?.request(action, on: target, isCulprit: isCulprit) }
        }
    }
}
