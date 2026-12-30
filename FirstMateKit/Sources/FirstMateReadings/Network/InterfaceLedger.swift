public struct InterfaceLedger: Sendable {
    private var previous: (instant: ContinuousClock.Instant, counters: [String: NetworkBytes])?

    public init() {}

    /// Returns `nil` for the first observation, which has nothing to compare with.
    ///
    /// - Parameter counters: Keyed by interface name.
    public mutating func activity(
        of counters: [String: NetworkBytes],
        at instant: ContinuousClock.Instant
    ) -> InterfaceActivity? {
        defer { previous = (instant, counters) }
        guard let previous, instant > previous.instant else { return nil }
        var moved = NetworkBytes.zero
        for (interface, counter) in counters {
            guard let baseline = previous.counters[interface] else { continue }
            moved.received += Self.increase(from: baseline.received, to: counter.received)
            moved.sent += Self.increase(from: baseline.sent, to: counter.sent)
        }
        let elapsed = (instant - previous.instant) / .seconds(1)
        return InterfaceActivity(
            speed: NetworkFigures(down: Double(moved.received) / elapsed, up: Double(moved.sent) / elapsed),
            moved: moved
        )
    }

    /// macOS gives ordinary apps only the low 32 bits of these counters, so they wrap every 4 GiB. If a wrap
    /// would mean an implausible amount, the interface was reset instead and nothing is counted.
    private static func increase(from earlier: UInt64, to later: UInt64) -> UInt64 {
        if later >= earlier { return later - earlier }
        let range: UInt64 = 1 << 32, mostPlausible: UInt64 = 1 << 30
        guard earlier < range else { return 0 }
        let wrapped = later + range - earlier
        return wrapped <= mostPlausible ? wrapped : 0
    }
}
