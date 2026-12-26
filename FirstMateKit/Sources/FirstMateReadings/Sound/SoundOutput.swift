/// The output that apps play to unless they have chosen another.
public struct SoundOutput: Hashable, Sendable {
    /// The Core Audio device UID.
    public let id: String
    public let name: String
    /// From 0 to 1. `nil` for outputs without a volume of their own, such as many displays.
    public let volume: Double?

    public init(id: String, name: String, volume: Double?) {
        self.id = id
        self.name = name
        self.volume = volume
    }
}
