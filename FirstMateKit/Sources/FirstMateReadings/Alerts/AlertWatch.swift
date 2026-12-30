import Foundation

/// Reports each problem once, when it starts.
///
/// Rules cover far more time than a reading does. The figures they need are collected here and not read from
/// history, which the user can turn off.
public struct AlertWatch: Sendable {
    /// The longest time one figure may stand for; anything longer is a gap. Live readings are seconds apart,
    /// and a saved sample can cover two minutes.
    private static let longestStep: (live: TimeInterval, saved: TimeInterval) = (30, 150)

    /// How long an earlier run's memory pressure alert still speaks for the pressure now. History does not keep
    /// the pressure, so whether it eased in between is unknown.
    private static let pressureAlertLife: TimeInterval = 3600

    private struct Snooze {
        let kind: AlertKind
        let app: AppIdentity
        let end: Date
    }

    private var snoozes: [Snooze] = []
    private var appWatches: [AlertKind: AppAlertWatch] = [:]
    private var pressureWatch: MemoryPressureWatch?
    private var spaceWatch: DiskSpaceWatch?

    public init(rules: [AlertRule]) {
        apply(rules)
    }

    /// A rule that is turned off loses what it has collected and starts from scratch when it is turned on.
    public mutating func apply(_ rules: [AlertRule]) {
        for rule in rules {
            switch rule.kind {
            case .busyProcessor, .growingMemory, .heavyWriting, .heavyTraffic:
                var watch = appWatches[rule.kind] ?? AppAlertWatch(rule: rule)
                watch.rule = rule
                appWatches[rule.kind] = rule.isOn ? watch : nil
            case .memoryPressure:
                var watch = pressureWatch ?? MemoryPressureWatch(rule: rule)
                watch.rule = rule
                pressureWatch = rule.isOn ? watch : nil
            case .lowDiskSpace:
                var watch = spaceWatch ?? DiskSpaceWatch(rule: rule)
                watch.apply(rule)
                spaceWatch = rule.isOn ? watch : nil
            }
        }
    }

    public mutating func observe(_ reading: some Reading) -> [RaisedAlert] {
        endSnoozes(at: reading.date)
        var alerts: [RaisedAlert] = []
        for kind in appWatches.keys {
            guard let figures = kind.figures(in: reading) else { continue }
            alerts += appWatches[kind]?.observe(figures, at: reading.date, longestStep: Self.longestStep.live) ?? []
        }
        if let memory = reading as? MemoryReading, let alert = pressureWatch?.observe(memory) { alerts.append(alert) }
        if let disk = reading as? DiskReading,
           let alert = spaceWatch?.observe(disk, longestStep: Self.longestStep.live) { alerts.append(alert) }
        return alerts
    }

    /// Reports the problem once more if it is still there when its snooze ends. A new end replaces the earlier one.
    public mutating func snooze(_ kind: AlertKind, for app: AppIdentity, until end: Date) {
        snoozes.removeAll { $0.kind == kind && $0.app == app }
        snoozes.append(Snooze(kind: kind, app: app, end: end))
    }

    private mutating func endSnoozes(at date: Date) {
        for snooze in snoozes where snooze.end <= date {
            appWatches[snooze.kind]?.forget(snooze.app)
            if snooze.kind == .memoryPressure { pressureWatch?.forget(snooze.app) }
        }
        snoozes.removeAll { $0.end <= date }
    }

    /// How far back the samples passed to `resume` and `refill` should reach. Heavy writing is left out,
    /// because history does not separate what an app writes from what it reads.
    ///
    /// This is one window more than a rule needs, so that after a pause of up to one window it can still
    /// judge the time before First Mate quit.
    public var spansToResume: [AlertKind: TimeInterval] {
        appWatches.filter { $0.key != .heavyWriting }
            .mapValues { $0.rule.window + UsageWindow.requiredPresence(for: $0.rule.window) }
    }

    /// Replays samples saved by an earlier run. The alerts they raise are dropped, because that run has
    /// already reported them.
    public mutating func resume(_ kind: AlertKind, from samples: [ReadingSample]) {
        for sample in samples {
            _ = appWatches[kind]?.observe(sample.figuresByApp, at: sample.date, longestStep: Self.longestStep.saved)
        }
    }

    /// - Parameter alerts: Newest first.
    public mutating func resume(from alerts: [RaisedAlert], at date: Date) {
        let latest = alerts.first { alert in
            alert.kind == .memoryPressure && (0...Self.pressureAlertLife).contains(date.timeIntervalSince(alert.date))
        }
        if let latest { pressureWatch?.resume(from: latest) }
    }

    /// Fills a window that has changed with samples from before the change.
    public mutating func refill(_ kind: AlertKind, from samples: [ReadingSample]) {
        appWatches[kind]?.refill(from: samples, longestStep: Self.longestStep.saved)
    }
}

extension AlertKind {
    fileprivate func figures(in reading: some Reading) -> [AppIdentity: Double]? {
        switch self {
        case .busyProcessor: (reading as? CPUReading)?.figuresByApp
        case .growingMemory: (reading as? MemoryReading)?.figuresByApp
        case .heavyWriting: (reading as? DiskReading)?.apps.figuresByApp(\.writing)
        case .heavyTraffic: (reading as? NetworkReading)?.figuresByApp
        case .memoryPressure, .lowDiskSpace: nil
        }
    }
}
