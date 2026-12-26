import Darwin
import FirstMateReadings

extension CoalitionID {
    /// Uses a `proc_pidinfo` request that the public headers leave out. It works for processes of any user.
    init?(ofProcess pid: Int32) {
        let coalitionInfoRequest: Int32 = 20
        var info = [UInt64](repeating: 0, count: 5)
        let size = Int32(info.count * MemoryLayout<UInt64>.stride)
        guard proc_pidinfo(pid, coalitionInfoRequest, 0, &info, size) > 0, info[0] != 0 else { return nil }
        self.init(info[0])
    }
}
