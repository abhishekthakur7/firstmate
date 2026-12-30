import Darwin
import FirstMateReadings

extension ProcessCounters {
    /// `nil` for processes of other users.
    init?(ofProcess pid: Int32) {
        var usage = rusage_info_v6()
        let status = withUnsafeMutablePointer(to: &usage) { pointer in
            pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(pid, RUSAGE_INFO_V6, $0)
            }
        }
        guard status == 0 else { return nil }
        self.init(
            cpuTime: MachTime.seconds(usage.ri_user_time + usage.ri_system_time),
            endedChildrenTime: MachTime.seconds(usage.ri_child_user_time + usage.ri_child_system_time),
            threads: proc_taskinfo(ofProcess: pid).map { Int($0.pti_threadnum) },
            cpuJoules: Double(usage.ri_energy_nj) / 1_000_000_000,
            footprint: usage.ri_phys_footprint,
            neuralEngineMemory: Int64(clamping: usage.ri_neural_footprint),
            disk: DiskBytes(read: usage.ri_diskio_bytesread, written: usage.ri_diskio_byteswritten)
        )
    }
}
