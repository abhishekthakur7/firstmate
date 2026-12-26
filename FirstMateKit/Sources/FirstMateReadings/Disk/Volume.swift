/// A disk as the Finder shows it. Sizes are in bytes.
public struct Volume: Sendable, Identifiable {
    /// The path it is mounted at.
    public let id: String
    public let name: String
    public let total: Double
    /// Includes `purgeable`.
    public let free: Double
    /// Taken by files that macOS deletes by itself when space is needed.
    public let purgeable: Double

    public var isStartup: Bool { id == "/" }
    public var used: Double { total - free }

    public init(id: String, name: String, total: Double, free: Double, purgeable: Double) {
        self.id = id
        self.name = name
        self.total = total
        self.free = free
        self.purgeable = purgeable
    }
}
