/// Memory moved to the startup disk, in bytes.
public struct SwapSpace: Sendable {
    public let used: Double
    /// Set aside on disk for swap. macOS grows and shrinks it as needed.
    public let allocated: Double

    public init(used: Double, allocated: Double) {
        self.used = used
        self.allocated = allocated
    }
}
