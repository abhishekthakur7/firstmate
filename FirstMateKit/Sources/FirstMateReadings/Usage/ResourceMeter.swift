public protocol ResourceMeter: Sendable {
    func counters(for census: AppCensus) -> ResourceCounters
}
