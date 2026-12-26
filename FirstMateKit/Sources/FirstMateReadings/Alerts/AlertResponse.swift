public struct AlertResponse: Sendable {
    public enum Choice: String, Sendable {
        /// The user clicked the notice itself, not one of its buttons.
        case show
        case quit
        case notToday
    }

    public let choice: Choice
    public let kind: AlertKind
    public let app: AppIdentity?

    public init(_ choice: Choice, kind: AlertKind, app: AppIdentity?) {
        self.choice = choice
        self.kind = kind
        self.app = app
    }
}
