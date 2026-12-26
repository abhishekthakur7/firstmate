import AppKit

extension NSApplication {
    /// Yields each time First Mate comes to the front, as when the user returns from System Settings.
    ///
    /// The notifications themselves are dropped because `Notification` is not `Sendable`.
    static var activations: AsyncMapSequence<NotificationCenter.Notifications, Void> {
        NotificationCenter.default.notifications(named: didBecomeActiveNotification).map { _ in () }
    }
}
