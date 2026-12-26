public enum Subject: Sendable {
    case cpu, memory, disk, network, gpu, energy, sensors, sound, projects
    /// The Mac as a whole.
    case overview
    /// First Mate itself: Settings and About.
    case app
}
