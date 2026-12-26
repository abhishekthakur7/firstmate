public enum SignalDelivery: Sendable {
    case delivered
    /// The process belongs to root or to another user.
    case notPermitted
    case ended
}
