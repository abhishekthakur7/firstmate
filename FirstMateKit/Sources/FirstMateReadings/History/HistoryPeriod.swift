import Foundation

/// The period of saved history that figures are added up over.
public enum HistoryPeriod: Hashable, Sendable {
    /// Since local midnight.
    case today
    case lastDay
    /// As far back as history is kept.
    case kept

    public func start(at now: Date, keeping retention: HistoryRetention, calendar: Calendar) -> Date {
        switch self {
        case .today: calendar.startOfDay(for: now)
        case .lastDay: now.addingTimeInterval(-HistoryRetention.oneDay.span)
        case .kept: now.addingTimeInterval(-retention.span)
        }
    }

    /// - Parameter beginning: The date of the first reading, or `nil` while it is not known yet.
    public func coverage(
        ofReadingsFrom beginning: Date?,
        at now: Date,
        keeping retention: HistoryRetention,
        calendar: Calendar
    ) -> HistoryCoverage {
        guard retention != .off else { return .sinceLaunch }
        let start = start(at: now, keeping: retention, calendar: calendar)
        if let beginning, beginning > start.addingTimeInterval(leeway(over: now.timeIntervalSince(start))) {
            return .since(beginning)
        }
        return switch self {
        case .today: .today
        case .lastDay: .days(1)
        case .kept: .days(retention.rawValue)
        }
    }

    /// How much may be missing at the start. Today begins at a fixed time, so only the one slot that its first
    /// sample can stand for is forgiven.
    private func leeway(over span: TimeInterval) -> TimeInterval {
        self == .today ? HistoryDetail.finest(reaching: span).slot : span / 10
    }
}
