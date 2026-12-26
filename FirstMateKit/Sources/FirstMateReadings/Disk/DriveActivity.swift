public struct DriveActivity: Sendable {
    public let rate: DiskRate
    /// Since the previous observation.
    public let moved: DiskBytes
}
