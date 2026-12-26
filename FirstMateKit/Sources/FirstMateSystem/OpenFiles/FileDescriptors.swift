import Darwin

/// The numbered table in which the kernel keeps everything a process has open.
struct FileDescriptors {
    private let pid: Int32
    private let entries: [proc_fdinfo]

    /// `nil` for processes of other users and for those that macOS protects.
    init?(of pid: Int32) {
        let stride = MemoryLayout<proc_fdinfo>.stride
        let size = proc_pidinfo(pid, PROC_PIDLISTFDS, 0, nil, 0)
        guard size > 0 else { return nil }
        var filled: Int32 = 0
        entries = Array(unsafeUninitializedCapacity: Int(size) / stride) { buffer, count in
            filled = proc_pidinfo(pid, PROC_PIDLISTFDS, 0, buffer.baseAddress, Int32(buffer.count * stride))
            count = max(0, Int(filled)) / stride
        }
        guard filled >= 0 else { return nil }
        self.pid = pid
    }

    var count: Int { entries.count }

    /// Leaves out files that have no path, such as deleted ones.
    var paths: [String] {
        entries.compactMap { entry in
            guard
                entry.proc_fdtype == UInt32(PROX_FDTYPE_VNODE),
                let file: vnode_fdinfowithpath = details(of: entry, PROC_PIDFDVNODEPATHINFO)
            else { return nil }
            let path = withUnsafeBytes(of: file.pvip.vip_path) { String(nullTerminated: $0) }
            return path.isEmpty ? nil : path
        }
    }

    var sockets: [socket_info] {
        entries.compactMap { entry in
            guard
                entry.proc_fdtype == UInt32(PROX_FDTYPE_SOCKET),
                let socket: socket_fdinfo = details(of: entry, PROC_PIDFDSOCKETINFO)
            else { return nil }
            return socket.psi
        }
    }

    /// `Details` must be the C type that the kernel writes for `flavor`.
    private func details<Details>(of entry: proc_fdinfo, _ flavor: Int32) -> Details? {
        withUnsafeTemporaryAllocation(of: Details.self, capacity: 1) { buffer in
            let size = Int32(MemoryLayout<Details>.size)
            guard
                let address = buffer.baseAddress,
                proc_pidfdinfo(pid, entry.proc_fd, flavor, address, size) == size
            else { return nil }
            return address.pointee
        }
    }
}
