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
    private let show: (ChartDestination) -> Void
    private let quit: (AppIdentity) -> Void
    private var snoozes: AlertSnoozes

    private(set) var rules: [AlertRule]
    /// Newest first, and `nil` until the log has been read.
    private(set) var logged: Excerpt<RaisedAlert>?
    /// Goes up with every new alert, so that views know when to read the log again.
    private(set) var revision = 0
    /// When the user last pressed Not Today on a notification.
    private(set) var dismissalDate: Date?

    /// - Parameters:
    ///   - show: Brings up the window with the chart that shows what an alert was about.
    ///   - quit: Asks the user to confirm before it quits the app.
    public init(
        monitor: AlertMonitor,
        log: any AlertLog,
        notifier: any AlertNotifier,
        permissions: PermissionCenter,
        look: LookPreferences,
        defaults: UserDefaults = .standard,
        show: @escaping (ChartDestination) -> Void,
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
            for await response in notifier.responses { await self?.act(on: response) }
        }
        Task { [weak self] in
            for snooze in self?.snoozesInForce ?? [] { await self?.passToMonitor(snooze.kind, for: snooze.app) }
        }
    }

    func change(_ rule: AlertRule) {
        guard let index = rules.firstIndex(where: { $0.kind == rule.kind }) else { return }
        rule.save(in: defaults, replacing: rules[index])
        rules[index] = rule
        Task { await monitor.apply(rules) }
    }

    var snoozesInForce: [AlertSnoozes.Snooze] { snoozes.inForce(at: .now) }

    func undo(_ snooze: AlertSnoozes.Snooze) {
        snoozes.remove(snooze)
        snoozes.save(in: defaults)
        Task { await monitor.snooze(snooze.kind, for: snooze.app, until: .now) }
    }

    func refreshLog() async {
        logged = await log.alerts()
    }

    /// Why the log lists nothing. Nil until it has been read, and while it lists an alert.
    func reasonLogIsEmpty(keeping retention: HistoryRetention) -> EmptyAlertLog? {
        guard let logged, logged.contents.isEmpty else { return nil }
        return EmptyAlertLog(rules: rules, retention: retention, isUnreadable: logged.isUnreadable)
    }

    func open(_ alert: RaisedAlert) {
        show(ChartDestination(reading: alert.kind.reading, app: alert.app, moment: alert.date))
    }

    private func act(on response: AlertResponse) async {
        switch (response.choice, response.app) {
        case (.notToday, let app?):
            snoozes.add(response.kind, for: app, at: .now)
            snoozes.save(in: defaults)
            dismissalDate = .now
            await passToMonitor(response.kind, for: app)
        case (.quit, let app?):
            await showCause(of: response)
            quit(app)
        case (.show, _), (_, nil):
            await showCause(of: response)
        }
    }

    /// A response does not say when its alert was raised, so the newest one like it is taken.
    private func showCause(of response: AlertResponse) async {
        let alerts = await log.alerts().contents
        if let alert = alerts.first(where: { $0.kind == response.kind && $0.app == response.app }) {
            open(alert)
        } else {
            show(ChartDestination(reading: response.kind.reading, app: response.app))
        }
    }

    /// The monitor reports a problem once, so it can only report one that outlasts its snooze if it knows the end.
    private func passToMonitor(_ kind: AlertKind, for app: AppIdentity) async {
        guard let end = snoozes.end(of: kind, for: app, at: .now) else { return }
        await monitor.snooze(kind, for: app, until: end)
    }

    /// Without permission an alert is only listed in First Mate. An alert never makes macOS ask for permission;
    /// only a button the user presses does.
    private func announce(_ alert: RaisedAlert) {
        revision += 1
        if let app = alert.app, snoozes.end(of: alert.kind, for: app, at: .now) != nil {
            Task { await passToMonitor(alert.kind, for: app) }
            return
        }
        Task {
            await permissions.refresh(.notifications)
            guard permissions.state(of: .notifications) == .granted else { return }
            await notifier.deliver(AlertNotice(alert, theme: look.theme))
        }
    }
}
