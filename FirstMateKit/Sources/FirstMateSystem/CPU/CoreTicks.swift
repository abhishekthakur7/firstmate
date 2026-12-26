import Darwin
import FirstMateReadings

/// Time one core has spent in each state since the Mac started. The counters wrap around.
struct CoreTicks: Sendable {
    private let user: UInt32
    private let system: UInt32
    private let idle: UInt32

    static func now() -> [CoreTicks] {
        var coreCount: natural_t = 0
        var info: processor_info_array_t?
        var infoCount: mach_msg_type_number_t = 0
        guard
            host_processor_info(MachHost.port, PROCESSOR_CPU_LOAD_INFO, &coreCount, &info, &infoCount) == KERN_SUCCESS,
            let info
        else { return [] }
        defer {
            let bytes = vm_size_t(infoCount) * vm_size_t(MemoryLayout<integer_t>.stride)
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info), bytes)
        }
        return (0..<Int(coreCount)).map { core in
            let states = info + core * Int(CPU_STATE_MAX)
            func ticks(_ state: Int32) -> UInt32 { UInt32(bitPattern: states[Int(state)]) }
            return CoreTicks(
                user: ticks(CPU_STATE_USER) &+ ticks(CPU_STATE_NICE),
                system: ticks(CPU_STATE_SYSTEM),
                idle: ticks(CPU_STATE_IDLE)
            )
        }
    }

    static func loads(from earlier: [CoreTicks], to later: [CoreTicks]) -> [CPULoad]? {
        guard !later.isEmpty, earlier.count == later.count else { return nil }
        return zip(earlier, later).map { $1.load(since: $0) }
    }

    private func load(since earlier: CoreTicks) -> CPULoad {
        let user = Double(user &- earlier.user)
        let system = Double(system &- earlier.system)
        let all = max(1, user + system + Double(idle &- earlier.idle))
        return CPULoad(user: user / all * 100, system: system / all * 100)
    }
}
