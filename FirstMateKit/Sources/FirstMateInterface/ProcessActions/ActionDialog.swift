import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct ActionDialog: View {
    @Environment(\.theme) private var theme
    let prompt: ActionFlow.Prompt
    let actions: ActionFlow

    var body: some View {
        switch prompt {
        case .confirm(let action, let target): confirmation(of: action, on: target)
        case .stop(let request): StopDialog(request: request, actions: actions)
        case .report(let action, let target, let outcome): report(outcome, of: action, on: target)
        case .openFiles(let target, let report): OpenFilesDialog(report: report, target: target, actions: actions)
        }
    }

    private var wording: ActionWording { ActionWording(voice: theme.voice) }

    private func confirmation(of action: ProcessAction, on target: ActionTarget) -> some View {
        let title = wording.title(of: action, on: target)
        var choices = [
            Dialog.Choice("Cancel", role: .cancel) { actions.closePrompt() },
            Dialog.Choice(title, role: action == .forceQuit ? .destructive : .standard) {
                actions.carryOut(action, on: target)
            },
        ]
        if action == .quit { choices += forceQuitChoice(for: target) }
        let badge: Dialog.Badge? = switch action {
        case .forceQuit: .warning
        case .pause: .pause
        case .quit, .restart, .resume: nil
        }
        return Dialog(
            icon: target.app.icon,
            badge: badge,
            title: wording.question(for: action, on: target),
            points: wording.points(for: action, on: target),
            message: wording.explanation(of: action, on: target),
            choices: choices
        )
    }

    private func report(_ outcome: ActionOutcome, of action: ProcessAction, on target: ActionTarget) -> some View {
        Dialog(
            icon: target.app.icon,
            badge: .warning,
            title: wording.headline(for: outcome, of: action, on: target),
            message: wording.explanation(for: outcome, of: action, on: target),
            choices: [Dialog.Choice("OK", role: .standard) { actions.closePrompt() }]
                + (outcome == .stillRunning && action != .forceQuit ? forceQuitChoice(for: target) : [])
        )
    }

    /// Asks for confirmation again, because a forced quit can lose work.
    private func forceQuitChoice(for target: ActionTarget) -> [Dialog.Choice] {
        guard actions.isAllowed(.forceQuit, on: target) else { return [] }
        return [
            Dialog.Choice(wording.title(of: .forceQuit, on: target) + "…", role: .alternative) {
                actions.request(.forceQuit, on: target)
            },
        ]
    }
}

extension View {
    /// Lets the views inside act on apps and processes, and shows the dialogs that go with it.
    func processActionDialogs(for actions: ActionFlow, theme: any Theme) -> some View {
        modifier(ProcessActionDialogs(actions: actions, theme: theme))
    }
}

private struct ProcessActionDialogs: ViewModifier {
    @Environment(\.isWindowVisible) private var isWindowVisible
    let actions: ActionFlow
    let theme: any Theme

    func body(content: Content) -> some View {
        content
            .environment(actions)
            .sheet(isPresented: Binding { actions.prompt != nil } set: { if !$0 { actions.closePrompt() } }) {
                if let prompt = actions.prompt {
                    ActionDialog(prompt: prompt, actions: actions).environment(\.theme, theme)
                }
            }
            .onChange(of: isWindowVisible) { if isWindowVisible { actions.dropOutdatedReports() } }
    }
}
