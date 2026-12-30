/// Why an app's sound could not be taken over, or was given back.
public enum SoundRefusal: String, Codable, Sendable {
    /// Not tried again while the app plays to that output, although an aggregate device can lose its microphone.
    case outputHasMicrophone
    /// Anything that may work the next time.
    case failed
}
