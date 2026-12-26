import Foundation
import IOKit

struct GraphicsChip {
    let name: String?
    let coreCount: Int?
    private let entry: io_registry_entry_t

    init?() {
        entry = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOAccelerator"))
        guard entry != 0 else { return nil }
        name = IORegistry.property("model", of: entry) as? String
        coreCount = IORegistry.property("gpu-core-count", of: entry) as? Int
    }

    /// `load` is in percent, `memory` in bytes of main memory.
    func statistics() -> (load: Double?, memory: Int64?) {
        let statistics = IORegistry.property("PerformanceStatistics", of: entry) as? [String: Any]
        return (
            (statistics?["Device Utilization %"] as? NSNumber)?.doubleValue,
            (statistics?["In use system memory"] as? NSNumber)?.int64Value
        )
    }

    /// Seconds of GPU time by pid. These are rough: compared with Metal's own timing, the driver reported
    /// between half and nine tenths of what a busy process used, and it can also report more than the
    /// process's coalition does.
    func timesByProcess() -> [Int32: TimeInterval]? {
        var clients: io_iterator_t = 0
        guard IORegistryEntryGetChildIterator(entry, kIOServicePlane, &clients) == KERN_SUCCESS else { return nil }
        var times: [Int32: TimeInterval] = [:]
        IORegistry.forEachEntry(in: clients) { client in
            guard
                let queues = IORegistry.property("AppUsage", of: client) as? [[String: Any]],
                let creator = IORegistry.property("IOUserClientCreator", of: client) as? String,
                let pid = Self.pid(in: creator)
            else { return }
            let nanoseconds = queues.reduce(0) { $0 + (($1["accumulatedGPUTime"] as? NSNumber)?.doubleValue ?? 0) }
            times[pid, default: 0] += nanoseconds / 1_000_000_000
        }
        return times
    }

    /// The creator reads like "pid 647, WindowServer".
    private static func pid(in creator: String) -> Int32? {
        creator.split(separator: ",").first?.split(separator: " ").last.flatMap { Int32($0) }
    }
}
