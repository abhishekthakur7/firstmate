public enum LoginItemState: Sendable {
    case off, on
    /// Switched off in System Settings. Only the user can switch it back on, and only there.
    case blocked
}
