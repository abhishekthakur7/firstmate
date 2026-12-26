public struct AccessoryBattery: Equatable, Identifiable, Sendable {
    public enum Kind: Sendable {
        case mouse, keyboard, trackpad, headphones, other
    }

    private static let lowCharge = 20.0

    public let id: Int
    public let name: String
    public let kind: Kind
    /// Percent, as the device reports it.
    public let charge: Double

    public var isLow: Bool { charge <= Self.lowCharge }

    public init(id: Int, name: String, kind: Kind, charge: Double) {
        self.id = id
        self.name = name
        self.kind = kind
        self.charge = charge
    }
}
