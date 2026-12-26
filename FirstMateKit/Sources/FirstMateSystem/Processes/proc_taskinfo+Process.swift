import Darwin

extension proc_taskinfo {
    /// `nil` for processes of other users.
    init?(ofProcess pid: Int32) {
        self.init()
        let size = Int32(MemoryLayout<Self>.size)
        guard proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &self, size) == size else { return nil }
    }
}
