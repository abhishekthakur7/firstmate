/// In bytes.
public struct MemoryComposition: Sendable {
    public let total: Double
    public let apps: Double
    /// Memory that macOS can neither compress nor swap out.
    public let wired: Double
    /// The space compressed memory takes, not its original size.
    public let compressed: Double
    /// Files kept in memory, and dropped when an app needs the space.
    public let cached: Double
    public let free: Double
    /// Memory missing from the kernel's counts, mostly set aside for the hardware.
    public let reserved: Double

    public var used: Double { apps + wired + compressed + reserved }

    public init(total: Double, apps: Double, wired: Double, compressed: Double, cached: Double, free: Double) {
        self.total = total
        self.apps = apps
        self.wired = wired
        self.compressed = compressed
        self.cached = cached
        self.free = free
        reserved = max(0, total - apps - wired - compressed - cached - free)
    }
}
