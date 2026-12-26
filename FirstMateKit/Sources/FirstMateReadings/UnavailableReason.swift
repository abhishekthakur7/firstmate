public enum UnavailableReason: Sendable {
    /// macOS shares the figure only with the process's owner and administrators.
    case ownedByAnotherUser
    /// macOS gives the figure only to apps with location access.
    case needsLocationAccess
    /// The system tool that supplies the figure has just started or has stopped answering.
    case sourceNotReady
}
