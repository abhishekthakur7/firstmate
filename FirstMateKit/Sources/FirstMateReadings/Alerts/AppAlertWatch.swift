import Foundation

/// An app that has raised an alert can raise another only after it has recovered.
struct AppAlertWatch: Sendable {
    /// An app has recovered once it is below this share of the limit. Without the margin, an app that
    /// hovers around the limit would raise one alert after another.
    private static let recoveryShare = 0.8

    private(set) var rule: AlertRule
    private var usage: UsageWindow
    private var raised: Set<AppIdentity> = []

    init(rule: AlertRule) {
        self.rule = rule
        usage = UsageWindow(span: rule.window)
    }

    /// Keeps the usage collected so far, unless the window changes.
    mutating func apply(_ rule: AlertRule) {
        if rule.window == self.rule.window { self.rule = rule } else { self = AppAlertWatch(rule: rule) }
    }

    mutating func observe(_ figures: [AppIdentity: Double], at date: Date, longestStep: TimeInterval) -> [RaisedAlert] {
        guard usage.add(figures, at: date, longestStep: longestStep), let amounts else { return [] }
        raised = raised.filter { amounts[$0, default: 0] >= rule.limit * Self.recoveryShare }
        // Nobody can quit macOS, and most of its work is on behalf of apps.
        let new = amounts.filter { app, amount in app != .macOS && amount >= rule.limit && !raised.contains(app) }
        raised.formUnion(new.keys)
        return new.sorted { $0.value > $1.value }.compactMap { app, amount in
            cause(app, amount: amount).map { RaisedAlert($0, under: rule, at: date) }
        }
    }

    /// `nil` until the window is full enough to judge.
    private var amounts: [AppIdentity: Double]? {
        switch rule.kind {
        case .busyProcessor: usage.averages
        case .growingMemory: usage.growth?.mapValues { $0.rise }
        case .heavyWriting, .heavyTraffic: usage.sums
        case .memoryPressure, .lowDiskSpace: nil
        }
    }

    private func cause(_ app: AppIdentity, amount: Double) -> RaisedAlert.Cause? {
        switch rule.kind {
        case .busyProcessor: .busyProcessor(app, percent: amount)
        case .growingMemory: .growingMemory(app, growth: amount, footprint: usage.growth?[app]?.level ?? 0)
        case .heavyWriting: .heavyWriting(app, bytes: amount)
        case .heavyTraffic: .heavyTraffic(app, bytes: amount)
        case .memoryPressure, .lowDiskSpace: nil
        }
    }
}
