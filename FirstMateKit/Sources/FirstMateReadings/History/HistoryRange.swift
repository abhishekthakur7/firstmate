import Foundation

public enum HistoryRange: CaseIterable, Sendable {
    case live, twelveHours, day, twoDays, threeDays, week

    /// `nil` for the live range, which shows whatever is in memory.
    public var span: TimeInterval? {
        switch self {
        case .live: nil
        case .twelveHours: 12 * 3600
        case .day: 86_400
        case .twoDays: 2 * 86_400
        case .threeDays: 3 * 86_400
        case .week: 7 * 86_400
        }
    }

    public func isAvailable(keeping retention: HistoryRetention) -> Bool {
        span.map { $0 <= retention.span } ?? true
    }

    /// The recorded time below which a chart would look nearly empty.
    public var leastRecorded: TimeInterval { (span ?? 0) / 10 }

    public func isWorthDrawing(_ samples: [ReadingSample]) -> Bool {
        guard let span else { return true }
        return Double(samples.count) * HistoryDetail.finest(reaching: span).slot >= leastRecorded
    }
}
