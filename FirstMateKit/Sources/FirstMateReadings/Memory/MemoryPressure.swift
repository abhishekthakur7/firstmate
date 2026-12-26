/// The raw values are saved, so they must not change.
public enum MemoryPressure: Int, Codable, Sendable {
    case normal = 0
    case high = 1
    case critical = 2
}
