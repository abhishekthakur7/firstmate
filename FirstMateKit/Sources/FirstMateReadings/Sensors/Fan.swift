public struct Fan: Equatable, Sendable {
    /// Counted from 1, in the order macOS lists the fans.
    public let number: Int
    /// Revolutions per minute. Zero is normal in a cool Mac.
    public let speed: Double
    /// The speeds the fan can turn at. A stopped fan is below this range.
    public let range: ClosedRange<Double>?

    public init(number: Int, speed: Double, range: ClosedRange<Double>?) {
        self.number = number
        self.speed = speed
        self.range = range
    }

    /// The position of `speed` within `range`, from 0 to 1. `nil` while the fan is stopped or its range is
    /// unknown.
    public var effort: Double? {
        guard speed > 0, let range, range.upperBound > range.lowerBound else { return nil }
        let effort = (speed - range.lowerBound) / (range.upperBound - range.lowerBound)
        return min(max(effort, 0), 1)
    }
}
