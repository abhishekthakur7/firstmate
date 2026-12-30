import FirstMateMonitoring
import FirstMateReadings
import Foundation
import Observation

/// Turns raised alerts into notifications, acts on their buttons, and holds the user's alert rules.
@Observable
public final class AlertCenter {
    private let monitor: AlertMonitor
    private let log: any AlertLog
    private let notifier: any AlertNotifier
    private let permissions: PermissionCenter
    private let look: LookPreferences
    private let defaults: UserDefaults
    private let show: (ReadingID) -> Void
    private let quit: (AppIdentity) -> Void
    private var snoozes: AlertSnoozes

    private(set) var rules: [AlertRule]
    /// Newest first, and `nil` until the log has been read.
    private(set) var recent: [RaisedAlert]?
    /// Goes up with every new alert, so that views know when to read the log again.
    private(set) var revision = 0
    /// When the user last pressed Not Today on a notification.
    private(set) var dismissalDate: Date?

    /// - Parameter quit: Asks the user to confirm before it quits the app.
    public init(
        monitor: AlertMonitor,
        log: any AlertLog,
        notifier: any AlertNotifier,
        permissions: PermissionCenter,
        look: LookPreferences,
        defaults: UserDefaults = .standard,
        show: @escaping (ReadingID) -> Void,
        quit: @escaping (AppIdentity) -> Void
    ) {
        self.monitor = monitor
        self.log = log
        self.notifier = notifier
        self.permissions = permissions
        self.look = look
        self.defaults = defaults
        self.show = show
        self.quit = quit
        snoozes = .saved(in: defaults)
        rules = AlertRule.saved(in: defaults)
        Task { [weak self] in
            for await alert in monitor.raised { self?.announce(alert) }
        }
        Task { [weak self] in
            for await response in notifier.responses { self?.act(on: response) }
        }
    }

    func change(_ rule: AlertRule) {
        guard let index = rules.firstIndex(where: { $0.kind == rule.kind }) else { return }
        rule.save(in: defaults, replacing: rules[index])
        rules[index] = rule
        Task { await monitor.apply(rules) }
    }

    func refreshRecent() async {
        recent = await log.alerts()
    }

    func open(_ alert: RaisedAlert) {
        show(alert.kind.reading)
    }

    private func act(on response: AlertResponse) {
        switch (response.choice, response.app) {
        case (.notToday, let app?):
            snoozes.add(response.kind, for: app, at: .now)
            snoozes.save(in: defaults)
            dismissalDate = .now
        case (.quit, let app?):
            show(response.kind.reading)
            quit(app)
        case (.show, _), (_, nil):
            show(response.kind.reading)
        }
    }

    /// Without permission an alert is only listed in First Mate. An alert never makes macOS ask for permission;
    /// only a button the user presses does.
    private func announce(_ alert: RaisedAlert) {
        revision += 1
        if let app = alert.app, let end = snoozes.end(of: alert.kind, for: app, at: .now) {
            Task { await monitor.snooze(alert.kind, for: app, until: end) }
            return
        }
        Task {
            await permissions.refresh(.notifications)
            guard permissions.state(of: .notifications) == .granted else { return }
            await notifier.deliver(AlertNotice(alert, theme: look.theme))
        }
    }
}
