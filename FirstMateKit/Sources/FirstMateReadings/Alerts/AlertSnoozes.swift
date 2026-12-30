import Foundation

/// Alerts silenced until the end of the day, each for one kind of alert and one app.
public struct AlertSnoozes: Sendable, Codable {
    public struct Snooze: Hashable, Sendable {
        public let kind: AlertKind
        public let app: AppIdentity
    }

    private struct SavedSnooze: Codable {
        let kind: String
        let app: AppIdentity
        let end: Date
    }

    private var snoozes: [SavedSnooze] = []

    public init() {}

    public mutating func add(_ kind: AlertKind, for app: AppIdentity, at date: Date, calendar: Calendar = .current) {
        guard let end = calendar.dateInterval(of: .day, for: date)?.end else { return }
        // Two notifications about the same trouble can both be answered with Not Today.
        snoozes.removeAll { $0.end <= date || ($0.kind == kind.rawValue && $0.app == app) }
        snoozes.append(SavedSnooze(kind: kind.rawValue, app: app, end: end))
    }

    /// When the alert is silenced until, or `nil` if it is not.
    public func end(of kind: AlertKind, for app: AppIdentity, at date: Date) -> Date? {
        snoozes.first { $0.kind == kind.rawValue && $0.app == app && date < $0.end }?.end
    }

    /// Oldest first.
    public func inForce(at date: Date) -> [Snooze] {
        snoozes.filter { date < $0.end }.compactMap { saved in
            AlertKind(rawValue: saved.kind).map { Snooze(kind: $0, app: saved.app) }
        }
    }

    public mutating func remove(_ snooze: Snooze) {
        snoozes.removeAll { $0.kind == snooze.kind.rawValue && $0.app == snooze.app }
    }
}
