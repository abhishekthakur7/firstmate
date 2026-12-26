public struct ProcessUsage<Figures: Summable>: Sendable, Identifiable {
    public let process: ProcessRecord
    public let figures: MeasuredValue<Figures>

    public var id: ProcessIdentity { process.id }
}
