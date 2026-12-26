/// Percent of a processor's, or a single core's, capacity.
public struct CPULoad: Sendable {
    public let user: Double
    public let system: Double

    public var total: Double { user + system }

    public init(user: Double, system: Double) {
        self.user = user
        self.system = system
    }
}
