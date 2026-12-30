import FirstMateReadings

struct SoundReport: Codable, Sendable {
    /// The loudest sample of each app since the previous report, from 0 to 1.
    var levels: [AppIdentity: Double] = [:]
    /// Apps whose sound could not be taken over, or was given back after a failure.
    var refused: [AppIdentity: SoundRefusal] = [:]
}
