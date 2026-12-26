import FirstMateReadings

enum ListeningPorts {
    /// Empty for processes of other users.
    static func of(_ pid: Int32) -> Set<UInt16> {
        let sockets = FileDescriptors(of: pid)?.sockets ?? []
        return sockets.reduce(into: []) { ports, socket in
            guard
                let socket = NetworkSocket(socket), socket.transport == .tcp,
                case .listening(let port, _) = socket.purpose
            else { return }
            ports.insert(port)
        }
    }
}
