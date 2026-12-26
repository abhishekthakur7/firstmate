import Darwin

/// Converts the unit of most of the kernel's time counters.
enum MachTime {
    private static let secondsPerTick = {
        var timebase = mach_timebase_info()
        mach_timebase_info(&timebase)
        return Double(timebase.numer) / Double(timebase.denom) / 1_000_000_000
    }()

    static func seconds(_ ticks: UInt64) -> Double { Double(ticks) * secondsPerTick }
}
