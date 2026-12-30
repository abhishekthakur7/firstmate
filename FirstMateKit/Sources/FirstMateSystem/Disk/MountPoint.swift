import Darwin

/// Where a volume that Finder shows is mounted.
struct MountPoint: Sendable {
    let path: String
    /// False for volumes on another computer, which may never answer.
    let isLocal: Bool

    /// Takes the kernel's own list, because asking any volume about itself could block.
    static func all() -> [MountPoint] {
        // The spare ones are for volumes mounted between the two calls.
        let capacity = Int(max(0, getfsstat(nil, 0, MNT_NOWAIT))) + 8
        var mounts = [Darwin.statfs](unsafeUninitializedCapacity: capacity) { buffer, count in
            let size = Int32(capacity * MemoryLayout<Darwin.statfs>.stride)
            count = Int(max(0, getfsstat(buffer.baseAddress, size, MNT_NOWAIT)))
        }
        mounts.removeAll { $0.f_flags & UInt32(MNT_DONTBROWSE) != 0 }
        return mounts.map { mount in
            MountPoint(
                path: withUnsafeBytes(of: mount.f_mntonname) { String(nullTerminated: $0) },
                isLocal: mount.f_flags & UInt32(MNT_LOCAL) != 0
            )
        }
    }
}
