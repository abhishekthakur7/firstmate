import Foundation

/// Alerts silenced until the end of the day, each for one kind of alert and one app.
public struct AlertSnoozes: Sendable, Codable {
    private struct Snooze: Codable {
        let kind: String
        let app: AppIdentity
        let end: Date
    }

    private var snoozes: [Snooze] = []

    public init() {}

    public mutating func add(_ kind: AlertKind, for app: AppIdentity, at date: Date, calendar: Calendar = .current) {
        guard let end = calendar.dateInterval(of: .day, for: date)?.end else { return }
        snoozes.removeAll { $0.end <= date }
        snoozes.append(Snooze(kind: kind.rawValue, app: app, end: end))
    }

    /// An alert that names no app is never silenced.
    public func isSilenced(_ kind: AlertKind, for app: AppIdentity?, at date: Date) -> Bool {
        snoozes.contains { $0.kind == kind.rawValue && $0.app == app && date < $0.end }
    }
}
