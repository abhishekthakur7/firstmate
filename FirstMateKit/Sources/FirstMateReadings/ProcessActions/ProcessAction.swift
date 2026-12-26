public enum ProcessAction: Hashable, Sendable {
    case quit
    case forceQuit
    case restart
    case pause
    case resume

    public var needsConfirmation: Bool { self != .resume }
}
