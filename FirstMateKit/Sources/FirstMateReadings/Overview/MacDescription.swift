public struct MacDescription: Sendable {
    /// The marketing name. `nil` when the Mac does not provide it.
    public let model: String?
    public let chipName: String
    /// In bytes.
    public let memory: Double
    public let systemVersion: String

    public init(model: String?, chipName: String, memory: Double, systemVersion: String) {
        self.model = model
        self.chipName = chipName
        self.memory = memory
        self.systemVersion = systemVersion
    }
}
