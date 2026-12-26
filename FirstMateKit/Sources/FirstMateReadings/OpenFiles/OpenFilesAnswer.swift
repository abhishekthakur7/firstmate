public enum OpenFilesAnswer: Sendable {
    case open(OpenFiles)
    /// The process belongs to root or to another user, or macOS protects it.
    case withheld
    case ended
}
