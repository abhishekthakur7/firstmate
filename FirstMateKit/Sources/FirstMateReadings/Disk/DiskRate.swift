/// Bytes per second.
public struct DiskRate: Summable {
    public let reading: Double
    public let writing: Double

    public var total: Double { reading + writing }

    public init(reading: Double, writing: Double) {
        self.reading = reading
        self.writing = writing
    }

    init(_ bytes: DiskBytes, over seconds: Double) {
        self.init(reading: Double(bytes.read) / seconds, writing: Double(bytes.written) / seconds)
    }

    public static let zero = DiskRate(reading: 0, writing: 0)

    public static func + (lhs: Self, rhs: Self) -> Self {
        DiskRate(reading: lhs.reading + rhs.reading, writing: lhs.writing + rhs.writing)
    }
}
