/// How warm a part is, by the standards of the inside of a Mac.
public enum HeatLevel: Equatable, Sendable {
    case cool, warm
    /// Normal for a busy chip.
    case working
    case hot

    /// Degrees Celsius. Above this, a chip soon slows itself down.
    public static let highestNormal = 95.0

    public init(celsius: Double) {
        self = switch celsius {
        case ..<50: .cool
        case ..<70: .warm
        case ..<Self.highestNormal: .working
        default: .hot
        }
    }
}
