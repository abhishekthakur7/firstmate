import Darwin
import FirstMateReadings
import Foundation

public actor KernelProcessLister: ProcessLister {
    private struct CachedRecord {
        let command: String
        let record: ProcessRecord
    }

    /// Building a record takes three system calls. It stays valid until the process runs another program or
    /// gets another parent.
    private var cache: [ProcessIdentity: CachedRecord] = [:]
    private let responsibility = ResponsibilityLookup()

    public init() {}

    public func runningProcesses() -> [ProcessRecord] {
        var current: [ProcessIdentity: CachedRecord] = [:]
        let table: [kinfo_proc] = Sysctl.array(for: [CTL_KERN, KERN_PROC, KERN_PROC_ALL], spareCapacity: 64) ?? []
        for entry in table where entry.kp_proc.p_stat != SZOMB {
            let id = entry.identity
            let parent = entry.kp_eproc.e_ppid
            let command = Self.command(of: entry)
            if let cached = cache[id], cached.command == command, cached.record.parent == parent {
                current[id] = cached
            } else {
                current[id] = CachedRecord(
                    command: command,
                    record: makeRecord(for: id, parent: parent, command: command)
                )
            }
        }
        cache = current
        return current.values.map(\.record)
    }

    private func makeRecord(for id: ProcessIdentity, parent: Int32, command: String) -> ProcessRecord {
        let path = Self.executablePath(of: id.pid)
        return ProcessRecord(
            id: id,
            parent: parent,
            responsible: responsibility.responsiblePID(for: id.pid),
            coalition: CoalitionID(ofProcess: id.pid),
            name: path.isEmpty ? command : path.fileName,
            executablePath: path
        )
    }

    private static func command(of entry: kinfo_proc) -> String {
        withUnsafeBytes(of: entry.kp_proc.p_comm) { String(nullTerminated: $0) }
    }

    private static func executablePath(of pid: Int32) -> String {
        withUnsafeTemporaryAllocation(byteCount: 4 * Int(MAXPATHLEN), alignment: 1) { buffer in
            let length = proc_pidpath(pid, buffer.baseAddress, UInt32(buffer.count))
            return String(decoding: buffer.prefix(Int(max(0, length))), as: UTF8.self)
        }
    }
}
