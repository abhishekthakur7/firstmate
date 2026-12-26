import Darwin
import FirstMateReadings

enum MemoryStatistics {
    static func composition() -> MemoryComposition? {
        var statistics = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let status = withUnsafeMutablePointer(to: &statistics) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(MachHost.port, HOST_VM_INFO64, $0, &count)
            }
        }
        guard status == KERN_SUCCESS, let total: UInt64 = Sysctl.value(named: "hw.memsize") else { return nil }

        let pageSize = Double(sysconf(_SC_PAGESIZE))
        func bytes(_ pages: some BinaryInteger) -> Double { Double(pages) * pageSize }
        let purgeable = bytes(statistics.purgeable_count)
        return MemoryComposition(
            total: Double(total),
            apps: max(0, bytes(statistics.internal_page_count) - purgeable),
            wired: bytes(statistics.wire_count),
            compressed: bytes(statistics.compressor_page_count),
            cached: bytes(statistics.external_page_count) + purgeable,
            // Pages read ahead are counted both as free and as cached files.
            free: max(0, bytes(statistics.free_count) - bytes(statistics.speculative_count))
        )
    }

    static func pressure() -> MemoryPressure? {
        let level: Int32? = Sysctl.value(named: "kern.memorystatus_vm_pressure_level")
        return switch level {
        case 1: .normal
        case 2: .high
        case 4: .critical
        default: nil
        }
    }

    static func swap() -> SwapSpace? {
        let usage: xsw_usage? = Sysctl.value(named: "vm.swapusage")
        return usage.map { SwapSpace(used: Double($0.xsu_used), allocated: Double($0.xsu_total)) }
    }
}
