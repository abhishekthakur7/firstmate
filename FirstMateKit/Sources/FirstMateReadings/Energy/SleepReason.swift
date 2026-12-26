public enum SleepReason: Equatable, Sendable {
    case playingSound
    case usingMicrophone
    /// In the words of the program that asked macOS to stay awake.
    case stated(String)

    private static let longest = 60

    /// Programs give macOS anything from a sentence to an internal identifier. `nil` unless `text` reads as words.
    public init?(stated text: String) {
        let looksLikeCode = text.contains { "_/:=".contains($0) } || text.dropLast().contains(".")
        guard
            text.contains(" "), text.count <= Self.longest, text.contains(where: \.isLowercase), !looksLikeCode
        else { return nil }
        self = .stated(text)
    }
}
