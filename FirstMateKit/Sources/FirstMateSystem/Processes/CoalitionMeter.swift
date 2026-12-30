import Darwin
import FirstMateReadings

/// Reads the resources a coalition has used, whichever user owns it, through a private kernel call.
///
/// The layout of the result could change with any macOS release, so the call is first checked against the
/// public figures for one process. If they disagree, `counters(of:)` always returns `nil` and callers add
/// up per-process figures instead.
struct CoalitionMeter: Sendable {
    private typealias Function = @convention(c) (UInt64, UnsafeMutableRawPointer, Int) -> Int32

    /// Positions in the kernel's `struct coalition_resource_usage` (`mach/coalition.h`), in 64-bit words.
    private enum Word {
        static let count = 64
        static let activeTime = 2
        static let cpuTime = 3
        static let bytesRead = 6
        static let bytesWritten = 7
        static let gpuTime = 8
        /// Nanojoules, estimated by the kernel. The struct also has a value for the Neural Engine, but it
        /// amounts to far more power than the chip can draw.
        static let cpuEnergy = 11
        static let gpuEnergy = 41
        static let footprint = 40
    }

    private let function: Function?

    init() {
        let function: Function? = PrivateFunction.named("coalition_info_resource_usage")
        self.function = function.flatMap { Self.agreesWithPublicFigures($0) ? $0 : nil }
    }

    func counters(of coalition: CoalitionID) -> CoalitionCounters? {
        guard let function else { return nil }
        return Self.withUsage(of: coalition, from: function) { words in
            CoalitionCounters(
                activeTime: MachTime.seconds(words[Word.activeTime]),
                cpuTime: MachTime.seconds(words[Word.cpuTime]),
                gpuTime: Double(words[Word.gpuTime]) / 1_000_000_000,
                joules: (Double(words[Word.cpuEnergy]) + Double(words[Word.gpuEnergy])) / 1_000_000_000,
                // Zero means this version of macOS does not fill the field in.
                footprint: words[Word.footprint] == 0 ? nil : words[Word.footprint],
                disk: DiskBytes(read: words[Word.bytesRead], written: words[Word.bytesWritten])
            )
        }
    }

    private static func withUsage<Result>(
        of coalition: CoalitionID,
        from function: Function,
        _ body: (UnsafeMutableBufferPointer<UInt64>) -> Result
    ) -> Result? {
        withUnsafeTemporaryAllocation(of: UInt64.self, capacity: Word.count) { words in
            words.initialize(repeating: 0)
            let size = Word.count * MemoryLayout<UInt64>.stride
            return function(coalition.rawValue, words.baseAddress!, size) == 0 ? body(words) : nil
        }
    }

    /// A coalition must have used at least as much CPU time as any one member, and no more than all cores
    /// could have provided. The busiest process gives the tightest lower bound. The coalition must also cover that
    /// process's disk bytes and memory. Only half the memory, because it may shrink between the two calls.
    private static func agreesWithPublicFigures(_ function: Function) -> Bool {
        var pids = [Int32](repeating: 0, count: 8192)
        let count = proc_listallpids(&pids, Int32(pids.count * MemoryLayout<Int32>.stride))
        let times = pids.prefix(Int(max(0, count))).map { (pid: $0, time: cpuTicks(of: $0)) }
        guard
            let busiest = times.max(by: { $0.time < $1.time }),
            let member = ProcessCounters(ofProcess: busiest.pid),
            let coalition = CoalitionID(ofProcess: busiest.pid)
        else { return false }
        return withUsage(of: coalition, from: function) { words in
            let most = mach_absolute_time() * UInt64(sysconf(_SC_NPROCESSORS_ONLN))
            return words[Word.cpuTime] >= busiest.time && words[Word.cpuTime] <= most
                && words[Word.bytesRead] >= member.disk.read
                && words[Word.bytesWritten] >= member.disk.written
                && (words[Word.footprint] == 0 || words[Word.footprint] >= member.footprint / 2)
        } ?? false
    }

    private static func cpuTicks(of pid: Int32) -> UInt64 {
        proc_taskinfo(ofProcess: pid).map { $0.pti_total_user + $0.pti_total_system } ?? 0
    }
}
