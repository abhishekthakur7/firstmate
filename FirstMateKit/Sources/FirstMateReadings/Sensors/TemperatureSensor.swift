/// A part with several sensors is reported twice, as their maximum and as their average.
public struct TemperatureSensor: Equatable, Sendable {
    public enum Part: Sendable {
        case performanceCores
        case efficiencyCores
        /// Used for chips whose sensors do not tell the kinds of cores apart.
        case processor
        case graphics
        /// On the chip, but in an unknown place. Reported only as its hottest spot.
        case elsewhereOnChip
        case storage
        case battery

        public var isProcessor: Bool {
            switch self {
            case .performanceCores, .efficiencyCores, .processor: true
            case .graphics, .elsewhereOnChip, .storage, .battery: false
            }
        }
    }

    public enum Scope: Sendable {
        case hottestSpot
        case average
        /// The part has only one sensor.
        case whole
    }

    public let part: Part
    public let scope: Scope
    public let celsius: Double
    /// True for chips whose sensors have not been verified. Their figures may include a safety margin.
    public let isEstimate: Bool

    public init(part: Part, scope: Scope, celsius: Double, isEstimate: Bool = false) {
        self.part = part
        self.scope = scope
        self.celsius = celsius
        self.isEstimate = isEstimate
    }
}
