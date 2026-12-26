import Darwin

enum MachHost {
    /// Kept for the life of the process, because every call to `mach_host_self()` adds a port reference
    /// that would have to be released.
    static let port = mach_host_self()
}
