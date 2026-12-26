public struct MemoryFigures: Summable {
    /// Bytes the kernel charges to a process, including compressed and swapped memory.
    public let footprint: Double

    public init(footprint: Double) {
        self.footprint = footprint
    }

    public static let zero = MemoryFigures(footprint: 0)

    public static func + (lhs: Self, rhs: Self) -> Self {
        MemoryFigures(footprint: lhs.footprint + rhs.footprint)
    }
}
