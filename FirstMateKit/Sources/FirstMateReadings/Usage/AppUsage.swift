public struct AppUsage<Figures: Summable>: Sendable, Identifiable {
    public let app: AppIdentity
    public let processes: [ProcessUsage<Figures>]
    /// Can exceed the sum of `processes`, because it includes work by processes that have ended.
    public let total: MeasuredValue<Figures>

    public var id: AppIdentity { app }
}
