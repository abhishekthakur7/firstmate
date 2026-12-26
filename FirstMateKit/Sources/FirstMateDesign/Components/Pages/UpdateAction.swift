/// What the update button does next. Each theme gives every stage its own colour.
public struct UpdateAction {
    public enum Stage: Sendable {
        case check, checking, upToDate, download, retry
    }

    let stage: Stage
    let title: String
    let perform: () -> Void

    public init(_ stage: Stage, title: String, perform: @escaping () -> Void = {}) {
        self.stage = stage
        self.title = title
        self.perform = perform
    }
}
