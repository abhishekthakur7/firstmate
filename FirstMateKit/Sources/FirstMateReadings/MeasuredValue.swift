/// A figure and how far it can be trusted. An unavailable figure must not be shown as zero.
public enum MeasuredValue<Value: Sendable>: Sendable {
    case measured(Value)
    case estimated(Value)
    case unavailable(UnavailableReason)

    public var value: Value? {
        switch self {
        case .measured(let value), .estimated(let value): value
        case .unavailable: nil
        }
    }
}
