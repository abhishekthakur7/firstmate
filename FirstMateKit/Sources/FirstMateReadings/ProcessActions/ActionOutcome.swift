public enum ActionOutcome: Equatable, Sendable {
    case completed
    /// The target was asked to end but has not. An app may be asking the user about unsaved work.
    case stillRunning
    case alreadyEnded
    case refused(ActionRules.Refusal)
    /// macOS refused access to every process of the target.
    case notPermitted
    /// Worked except for `untouched` processes, to which macOS refused access.
    case partlyPermitted(untouched: Int)
    case closedButNotReopened
}
