import Darwin

enum Sysctl {
    static func value<Value: BitwiseCopyable>(named name: String) -> Value? {
        withUnsafeTemporaryAllocation(of: Value.self, capacity: 1) { buffer in
            var size = MemoryLayout<Value>.size
            guard
                sysctlbyname(name, buffer.baseAddress, &size, nil, 0) == 0,
                size == MemoryLayout<Value>.size
            else { return nil }
            return buffer[0]
        }
    }

    static func text(named name: String) -> String? {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0 else { return nil }
        var bytes = [UInt8](repeating: 0, count: size)
        guard sysctlbyname(name, &bytes, &size, nil, 0) == 0 else { return nil }
        return String(nullTerminated: bytes)
    }

    /// `Element` must be the C type the kernel writes. It cannot be constrained to `BitwiseCopyable`, because
    /// Swift does not import structs with unions, such as `kinfo_proc`, as that.
    ///
    /// - Parameter spareCapacity: Room for elements that appear between asking for the size and asking for
    ///   the elements. Without enough of it the kernel refuses the second call.
    static func array<Element>(for query: [Int32], spareCapacity: Int = 0) -> [Element]? {
        var query = query
        let queryLength = UInt32(query.count)
        let stride = MemoryLayout<Element>.stride
        var size = 0
        guard sysctl(&query, queryLength, nil, &size, nil, 0) == 0 else { return nil }
        let capacity = size / stride + spareCapacity
        var status: Int32 = 0
        let elements = [Element](unsafeUninitializedCapacity: capacity) { buffer, count in
            size = capacity * stride
            status = sysctl(&query, queryLength, buffer.baseAddress, &size, nil, 0)
            count = status == 0 ? size / stride : 0
        }
        return status == 0 ? elements : nil
    }
}
