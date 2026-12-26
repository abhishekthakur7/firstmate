public struct AppVolume: Hashable, Sendable {
    public static let full = AppVolume(level: 1, isMuted: false)

    /// From 0 to 1, where 1 leaves the app's sound unchanged.
    public var level: Double
    public var isMuted: Bool

    public init(level: Double, isMuted: Bool) {
        self.level = min(max(level, 0), 1)
        self.isMuted = isMuted
    }

    /// Restores a level saved by an earlier launch. Mutes are not saved, and a nearly silent level is raised
    /// until it can be heard, so that nobody has to wonder why an app makes no sound.
    public init(remembered level: Double) {
        self.init(level: max(level, 0.1), isMuted: false)
    }

    /// The factor applied to the amplitude. Squared, because hearing is not linear: at half the amplitude an
    /// app hardly sounds quieter.
    var gain: Double { isMuted ? 0 : level * level }
}
