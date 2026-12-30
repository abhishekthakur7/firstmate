/// Keeps alerts as long as history is kept, or until First Mate quits when history is off.
public protocol AlertLog: Sendable {
    func record(_ alert: RaisedAlert) async
    func alerts() async -> AlertExcerpt
}
