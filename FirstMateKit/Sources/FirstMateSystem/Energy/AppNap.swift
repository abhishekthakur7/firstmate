import Darwin

enum AppNap {
    /// `PROC_FLAG_SUPPRESSED`, which the public header leaves out.
    private static let suppressed: UInt32 = 0x800000

    /// `false` as well for processes of other users, about which the kernel says nothing.
    static func isActive(for pid: Int32) -> Bool {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size else { return false }
        return info.pbi_flags & suppressed != 0
    }
}
