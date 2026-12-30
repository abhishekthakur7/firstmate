public struct SoundState: Sendable {
    public var apps: [SoundingApp] = []
    public var output: SoundOutput?
    /// The peak level since the previous state, from 0 to 1. Only for apps whose volume is changed.
    public var levels: [AppIdentity: Double] = [:]
    /// Apps whose sound First Mate does not control although their volume is changed. They play at full volume.
    public var refused: [AppIdentity: SoundRefusal] = [:]
    /// True after the audio process has crashed too often. Every app then plays at full volume.
    public var hasGivenUp = false

    public init() {}
}
