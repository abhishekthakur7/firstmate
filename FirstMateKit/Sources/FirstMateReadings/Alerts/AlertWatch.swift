import Foundation

/// Reports each problem once, when it starts.
///
/// Rules cover far more time than a reading does. The figures they need are collected here and not read from
/// history, which the user can turn off.
public struct AlertWatch: Sendable {
    /// The longest time one figure may stand for; anything longer is a gap. Live readings are seconds apart,
    /// and a saved sample can cover two minutes.
    private static let longestStep: (live: TimeInterval, saved: TimeInterval) = (30, 150)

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
                watch.apply(rule)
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

    /// How far back the samples passed to `resume` should reach. Heavy writing is left out, because history
    /// does not separate what an app writes from what it reads.
    ///
    /// This is one window more than a rule needs, so that after a pause of up to one window it can still
    /// judge the time before First Mate quit.
    public func spansToResume(from reading: ReadingID) -> [AlertKind: TimeInterval] {
        appWatches.filter { $0.key.reading == reading && $0.key != .heavyWriting }
            .mapValues { $0.rule.window + UsageWindow.requiredPresence(for: $0.rule.window) }
    }

    /// Replays samples saved by an earlier run. The alerts they raise are dropped, because that run has
    /// already reported them.
    public mutating func resume(_ kind: AlertKind, from samples: [ReadingSample]) {
        for sample in samples {
            _ = appWatches[kind]?.observe(sample.figuresByApp, at: sample.date, longestStep: Self.longestStep.saved)
        }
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
