import Darwin
import FirstMateReadings
import Foundation

extension kinfo_proc {
    init?(ofProcess pid: Int32) {
        var query = [CTL_KERN, KERN_PROC, KERN_PROC_PID, pid]
        var entry = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        guard sysctl(&query, 4, &entry, &size, nil, 0) == 0, size > 0 else { return nil }
        self = entry
    }

    var identity: ProcessIdentity {
        let start = kp_proc.p_un.__p_starttime
        return ProcessIdentity(
            pid: kp_proc.p_pid,
            startedAt: Date(timeIntervalSince1970: Double(start.tv_sec) + Double(start.tv_usec) / 1_000_000)
        )
    }
}
