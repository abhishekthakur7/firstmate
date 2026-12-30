import Foundation

/// The time that figures actually cover, which can be less than the `HistoryPeriod` asked for.
public enum HistoryCoverage: Equatable, Sendable {
    case today
    case days(Int)
    /// The first reading came after the start of the period.
    case since(Date)
    /// History is off.
    case sinceLaunch
    /// Saved history could not be read, so there are no figures.
    case unreadable
}
