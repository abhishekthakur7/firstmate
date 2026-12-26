import Foundation

/// How long history is kept. The raw value is a number of days, and is saved in the user's settings.
public enum HistoryRetention: Int, CaseIterable, Sendable {
    case off = 0
    case oneDay = 1
    case twoDays = 2
    case threeDays = 3
    case week = 7

    public static let standard = Self.oneDay

    public var span: TimeInterval { TimeInterval(rawValue) * 86_400 }
}
