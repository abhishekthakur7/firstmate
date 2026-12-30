import AppKit
import FirstMateReadings

/// Quits First Mate when the user chooses to in its own interface, and asks first if that resumes any apps.
///
/// Logging out, installing an update and the like call `terminate` instead, because nobody may be there to answer.
public final class QuitCommand {
    private let actions: ProcessActions
    private let look: LookPreferences
    private var isAsking = false

    public init(actions: ProcessActions, look: LookPreferences) {
        self.actions = actions
        self.look = look
    }

    public func perform() {
        guard !actions.pausedProcesses.isEmpty else { return NSApplication.shared.terminate(nil) }
        guard !isAsking else { return }
        isAsking = true
        Task {
            let apps = await actions.appsWithPausedProcesses()
            // Inside this task, the alert and quitting would both block the main queue, which each of them needs.
            RunLoop.main.perform(inModes: [.common]) {
                MainActor.assumeIsolated {
                    if apps.isEmpty || self.confirms(resuming: apps) { NSApplication.shared.terminate(nil) }
                    self.isAsking = false
                }
            }
        }
    }

    private func confirms(resuming apps: [ActionTarget]) -> Bool {
        let wording = QuitWording(voice: look.theme.voice)
        let alert = NSAlert()
        alert.messageText = wording.question
        alert.informativeText = wording.explanation(
            resuming: apps.filter(actions.isPaused).map(\.name),
            partsOf: apps.filter { !actions.isPaused($0) }.map(\.name)
        )
        alert.addButton(withTitle: "Quit")
        alert.addButton(withTitle: "Cancel")
        // AppKit would otherwise refuse to quit for a logout or an update until the question is answered.
        alert.window.preventsApplicationTerminationWhenModal = false
        // The popover does not bring First Mate to the front, and Return and Escape have to reach the alert.
        NSApplication.shared.activate()
        return alert.runModal() == .alertFirstButtonReturn
    }
}
