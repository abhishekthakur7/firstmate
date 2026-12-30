import AppKit
import FirstMateMonitoring

/// Notices when someone begins or stops looking at the readings.
public final class AudienceWatch: NSObject {
    private let follow: (Audience) -> Void
    private var isDisplayAsleep = false

    /// - Parameter follow: Called whenever the audience may have changed.
    public init(follow: @escaping (Audience) -> Void) {
        self.follow = follow
        super.init()
        let windows = NotificationCenter.default, workspace = NSWorkspace.shared.notificationCenter
        // A closed popover is released before it could say that it is out of sight, so closing counts too.
        for change in [NSWindow.didChangeOcclusionStateNotification, NSWindow.willCloseNotification] {
            windows.addObserver(self, selector: #selector(windowChanged), name: change, object: nil)
        }
        workspace.addObserver(
            self, selector: #selector(displaySlept), name: NSWorkspace.screensDidSleepNotification, object: nil
        )
        workspace.addObserver(
            self, selector: #selector(displayWoke), name: NSWorkspace.screensDidWakeNotification, object: nil
        )
    }

    @objc private func windowChanged() {
        // A window that is about to close is still visible.
        Task { report() }
    }

    @objc private func displaySlept() {
        isDisplayAsleep = true
        report()
    }

    @objc private func displayWoke() {
        isDisplayAsleep = false
        report()
    }

    private func report() {
        let isWatching = NSApplication.shared.windows.contains(where: showsReadings)
        follow(isDisplayAsleep ? .absent : isWatching ? .watching : .glancing)
    }

    /// The menu bar item is a window too, and is always visible.
    private func showsReadings(_ window: NSWindow) -> Bool {
        guard window is PopoverPanel || window.identifier?.rawValue == MainWindow.id else { return false }
        // A window that has just closed keeps its old occlusion state for a moment.
        return window.isVisible && window.occlusionState.contains(.visible)
    }
}
