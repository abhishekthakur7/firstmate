import Darwin
import FirstMateReadings

extension NetworkSocket {
    /// `nil` unless the socket is a TCP or UDP one that is in use.
    init?(_ socket: socket_info) {
        switch Int(socket.soi_kind) {
        case SOCKINFO_TCP:
            let connection = socket.soi_proto.pri_tcp
            self.init(.tcp, phase: Self.phase(ofState: connection.tcpsi_state), connection.tcpsi_ini)
        case SOCKINFO_IN where socket.soi_protocol == IPPROTO_UDP:
            self.init(.udp, phase: .open, socket.soi_proto.pri_in)
        default:
            return nil
        }
    }

    private init?(_ transport: Transport, phase: Phase, _ ends: in_sockinfo) {
        let isIPv6 = Int32(ends.insi_vflag) & INI_IPV6 != 0
        func address(_ port: Int32, _ v4: in_addr, _ v6: in6_addr) -> SocketAddress {
            // The kernel keeps ports in network byte order.
            let port = UInt16(bigEndian: UInt16(truncatingIfNeeded: port))
            return SocketAddress(host: isIPv6 ? Self.host(v6) : Self.host(v4), port: port)
        }
        let remote = address(ends.insi_fport, ends.insi_faddr.ina_46.i46a_addr4, ends.insi_faddr.ina_6)
        self.init(
            transport: transport,
            phase: phase,
            local: address(ends.insi_lport, ends.insi_laddr.ina_46.i46a_addr4, ends.insi_laddr.ina_6),
            remote: remote.port == 0 ? nil : remote
        )
    }

    private static func phase(ofState state: Int32) -> Phase {
        switch state {
        case TSI_S_LISTEN: .listening
        case TSI_S_SYN_SENT, TSI_S_SYN_RECEIVED: .opening
        case TSI_S_ESTABLISHED: .open
        default: .closing
        }
    }

    private static func host(_ address: in_addr) -> String? {
        address.s_addr == INADDR_ANY.bigEndian ? nil : text(of: address, family: AF_INET)
    }

    private static func host(_ address: in6_addr) -> String? {
        var address = address
        let isEmpty = withUnsafeMutableBytes(of: &address) { bytes in
            // The kernel hides the interface's number in the second pair of a link-local address.
            if bytes[0] == 0xFE, bytes[1] & 0xC0 == 0x80 {
                bytes[2] = 0
                bytes[3] = 0
            }
            return bytes.allSatisfy { $0 == 0 }
        }
        return isEmpty ? nil : text(of: address, family: AF_INET6)
    }

    private static func text<Address>(of address: Address, family: Int32) -> String? {
        withUnsafeTemporaryAllocation(of: CChar.self, capacity: Int(INET6_ADDRSTRLEN)) { buffer in
            withUnsafePointer(to: address) {
                inet_ntop(family, $0, buffer.baseAddress, socklen_t(buffer.count)).map { String(cString: $0) }
            }
        }
    }
}
