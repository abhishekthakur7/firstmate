public struct BatteryHealth: Equatable, Sendable {
    public enum Condition: Sendable {
        case normal
        case serviceRecommended
    }

    /// Percent of the battery's capacity when new.
    public let maximumCapacity: Double?
    public let condition: Condition?
    public let cycleCount: Int?

    public init(maximumCapacity: Double?, condition: Condition?, cycleCount: Int?) {
        self.maximumCapacity = maximumCapacity
        self.condition = condition
        self.cycleCount = cycleCount
    }
}
