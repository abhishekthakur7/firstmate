import Foundation

public struct AlertNotice: Sendable {
    public struct Button: Sendable {
        public let choice: AlertResponse.Choice
        public let title: String

        public init(_ choice: AlertResponse.Choice, title: String) {
            self.choice = choice
            self.title = title
        }
    }

    public let id: UUID
    public let title: String
    public let body: String
    /// PNG data.
    public let picture: Data?
    public let kind: AlertKind
    public let app: AppIdentity?
    public let buttons: [Button]

    public init(
        id: UUID,
        title: String,
        body: String,
        picture: Data?,
        kind: AlertKind,
        app: AppIdentity?,
        buttons: [Button]
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.picture = picture
        self.kind = kind
        self.app = app
        self.buttons = buttons
    }
}
