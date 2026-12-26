public struct CoreCluster: Sendable {
    public enum Kind: Sendable {
        case performance
        case efficiency
    }

    public let kind: Kind
    /// The current speed is not given, because reading it needs administrator rights.
    public let topSpeedInGHz: Double?
    public let cores: [CPULoad]

    public init(kind: Kind, topSpeedInGHz: Double?, cores: [CPULoad]) {
        self.kind = kind
        self.topSpeedInGHz = topSpeedInGHz
        self.cores = cores
    }
}
