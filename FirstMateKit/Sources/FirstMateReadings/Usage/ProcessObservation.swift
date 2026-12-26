/// The running processes and their counters at one wake-up of the monitor. All probes that are due share it,
/// so each counter is read only once.
public actor ProcessObservation {
    public nonisolated let census: AppCensus
    /// Read on first use, because some wake-ups need none.
    public private(set) lazy var counters = meter.counters(for: census)
    private let meter: any ResourceMeter

    public init(census: AppCensus, meter: any ResourceMeter) {
        self.census = census
        self.meter = meter
    }
}
