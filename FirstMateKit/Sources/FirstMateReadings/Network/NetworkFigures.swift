/// Bytes per second.
public struct NetworkFigures: Summable, Equatable {
    public let down: Double
    public let up: Double

    public var total: Double { down + up }

    public init(down: Double, up: Double) {
        self.down = down
        self.up = up
    }

    public static let zero = NetworkFigures(down: 0, up: 0)

    public static func + (lhs: Self, rhs: Self) -> Self {
        NetworkFigures(down: lhs.down + rhs.down, up: lhs.up + rhs.up)
    }
}
