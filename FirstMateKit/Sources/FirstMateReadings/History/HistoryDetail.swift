import Foundation

/// How closely spaced the samples in history are. Finer levels reach back less far, to keep history small.
public enum HistoryDetail: Int, CaseIterable, Sendable {
    case everyReading, twoMinutes, fiveMinutes, halfHour

    /// The time each sample stands for. The longest slot must be a multiple of every other.
    public var slot: TimeInterval {
        switch self {
        case .everyReading: 0
        case .twoMinutes: 120
        case .fiveMinutes: 300
        case .halfHour: 1800
        }
    }

    public var reach: TimeInterval {
        switch self {
        case .everyReading: 3600
        case .twoMinutes: 12 * 3600
        case .fiveMinutes: 2 * 86_400
        case .halfHour: HistoryRetention.week.span
        }
    }

    /// The finest level that reaches back this far, give or take one slot.
    public static func finest(reaching age: TimeInterval) -> HistoryDetail {
        allCases.first { $0.reach + $0.slot >= age } ?? .halfHour
    }
}
