/// A process connected to Core Audio. Many are connected without playing anything.
public struct AudioClient: Hashable, Sendable {
    public let pid: Int32
    /// Whether it has a stream open to an output. The stream itself may be silent.
    public let isPlaying: Bool
    /// The Core Audio device UID of the output it plays to.
    public let output: String?

    public init(pid: Int32, isPlaying: Bool, output: String?) {
        self.pid = pid
        self.isPlaying = isPlaying
        self.output = output
    }
}
