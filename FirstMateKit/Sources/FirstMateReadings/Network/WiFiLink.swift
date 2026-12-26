public struct WiFiLink: Sendable {
    public enum Strength: Sendable {
        case strong
        case fair
        case weak
    }

    public let networkName: MeasuredValue<String>
    /// In dBm. Closer to zero is stronger.
    public let signal: Int
    public let megabitsPerSecond: Double
    public let channel: Int?
    public let bandInGHz: Double?
    public let security: String?

    public var strength: Strength {
        switch signal {
        case (-60)...: .strong
        case (-70)...: .fair
        default: .weak
        }
    }

    public init(
        networkName: MeasuredValue<String>,
        signal: Int,
        megabitsPerSecond: Double,
        channel: Int?,
        bandInGHz: Double?,
        security: String?
    ) {
        self.networkName = networkName
        self.signal = signal
        self.megabitsPerSecond = megabitsPerSecond
        self.channel = channel
        self.bandInGHz = bandInGHz
        self.security = security
    }
}
