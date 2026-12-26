public struct PowerFlow: Equatable, Sendable {
    public enum Place: Sendable {
        case wholeMac, battery, adapter
    }

    public let place: Place
    public let watts: Double?
    public let volts: Double?
    /// Negative while the battery is being drained.
    public let amperes: Double?
    /// True when `amperes` was calculated from `watts` and `volts`.
    public let isCurrentEstimated: Bool

    public init(place: Place, watts: Double?, volts: Double?, amperes: Double?, isCurrentEstimated: Bool = false) {
        self.place = place
        self.watts = watts
        self.volts = volts
        self.amperes = amperes
        self.isCurrentEstimated = isCurrentEstimated
    }
}
