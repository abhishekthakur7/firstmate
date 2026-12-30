/// Keeps alerts as long as history is kept, or until First Mate quits when history is off.
public protocol AlertLog: Sendable {
    func record(_ alert: RaisedAlert) async
    /// Newest first.
    func alerts() async -> Excerpt<RaisedAlert>
}
