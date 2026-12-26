import Foundation

extension Double {
    var wholePercent: String { percent(decimals: 0) }

    /// For values where 100 already means the whole.
    func percent(decimals: Int) -> String {
        formatted(.number.precision(.fractionLength(decimals))) + "%"
    }

    /// For a value in seconds: "1:02:03".
    var clockText: String {
        Duration.seconds(self).formatted(.time(pattern: .hourMinuteSecond))
    }
}
