/// One request to macOS not to let the Mac or its display go to sleep when idle.
public struct SleepAssertion: Sendable {
    public let holder: Int32
    /// The process the holder acts for, as the system's sound service does for whatever is playing.
    public let beneficiary: Int32?
    public let reason: SleepReason?

    public init(holder: Int32, beneficiary: Int32?, reason: SleepReason?) {
        self.holder = holder
        self.beneficiary = beneficiary
        self.reason = reason
    }
}
