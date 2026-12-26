import Darwin
import FirstMateReadings

enum InterfaceCounters {
    /// Ethernet, Wi-Fi and direct links to nearby devices. What tunnels and bridges carry also passes
    /// through one of these, so counting them would count it twice.
    private static let countedPrefixes = ["en", "awdl", "llw"]

    static func now() -> [String: NetworkBytes] {
        var counters: [String: NetworkBytes] = [:]
        let table: [UInt8] = Sysctl.array(for: [CTL_NET, PF_ROUTE, 0, 0, NET_RT_IFLIST2, 0], spareCapacity: 4096) ?? []
        table.withUnsafeBytes { bytes in
            var offset = 0
            while offset + MemoryLayout<if_msghdr>.size <= bytes.count {
                let header = bytes.loadUnaligned(fromByteOffset: offset, as: if_msghdr.self)
                guard header.ifm_msglen > 0 else { break }
                if header.ifm_type == RTM_IFINFO2, offset + MemoryLayout<if_msghdr2>.size <= bytes.count {
                    let interface = bytes.loadUnaligned(fromByteOffset: offset, as: if_msghdr2.self)
                    let name = name(in: bytes[(offset + MemoryLayout<if_msghdr2>.size)...])
                    if let name, countedPrefixes.contains(where: name.hasPrefix) {
                        counters[name] = NetworkBytes(
                            received: interface.ifm_data.ifi_ibytes,
                            sent: interface.ifm_data.ifi_obytes
                        )
                    }
                }
                offset += Int(header.ifm_msglen)
            }
        }
        return counters
    }

    /// An interface's header is followed by its link address, which starts with its name. `if_indextoname`
    /// would give the same name, but lists every interface on each call.
    private static func name(in address: Slice<UnsafeRawBufferPointer>) -> String? {
        let bytes = UnsafeRawBufferPointer(rebasing: address)
        guard bytes.count >= MemoryLayout<sockaddr_dl>.size else { return nil }
        let link = bytes.loadUnaligned(as: sockaddr_dl.self)
        guard link.sdl_family == AF_LINK, let start = MemoryLayout<sockaddr_dl>.offset(of: \.sdl_data) else { return nil }
        return String(decoding: bytes.dropFirst(start).prefix(Int(link.sdl_nlen)), as: UTF8.self)
    }
}
