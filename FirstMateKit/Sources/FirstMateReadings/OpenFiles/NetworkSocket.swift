/// What a process uses the network for. Two sockets are equal when the difference between them says nothing to a
/// person, such as the local port of a connection.
public struct NetworkSocket: Hashable, Sendable {
    public enum Transport: Hashable, Sendable {
        case tcp, udp
    }

    public enum Phase: Sendable {
        case listening, opening, open, closing
    }

    public enum Reach: Hashable, Sendable {
        case thisMac
        case anyDevice
        /// Only through the network that this address of the Mac belongs to.
        case address(String)
    }

    public enum Purpose: Hashable, Sendable {
        case listening(port: UInt16, reach: Reach)
        case connected(to: SocketAddress)
        case connecting(to: SocketAddress)
        case closing(to: SocketAddress)
    }

    public let transport: Transport
    public let purpose: Purpose

    /// `nil` for a socket that is not in use yet, or no longer.
    public init?(transport: Transport, phase: Phase, local: SocketAddress, remote: SocketAddress?) {
        self.transport = transport
        // UDP has no phase for listening: a socket without a remote address takes messages from anyone.
        if phase == .listening || (transport == .udp && remote == nil) {
            guard local.port != 0 else { return nil }
            let reach = local.isOnThisMac ? Reach.thisMac : local.host.map { .address($0) } ?? .anyDevice
            purpose = .listening(port: local.port, reach: reach)
        } else if let remote {
            purpose = switch phase {
            case .opening: .connecting(to: remote)
            case .closing: .closing(to: remote)
            case .open, .listening: .connected(to: remote)
            }
        } else {
            return nil
        }
    }

    /// Listening sockets first, by port.
    var rank: (Int, String, UInt16) {
        switch purpose {
        case .listening(let port, _): (transport == .tcp ? 0 : 1, "", port)
        case .connected(let remote): (2, remote.host ?? "", remote.port)
        case .connecting(let remote): (3, remote.host ?? "", remote.port)
        case .closing(let remote): (4, remote.host ?? "", remote.port)
        }
    }
}
