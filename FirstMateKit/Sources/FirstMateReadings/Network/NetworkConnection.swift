/// The interface that internet traffic goes through.
public struct NetworkConnection: Sendable {
    public let interfaceName: String
    public let localAddress: String?
    public let ipv6Address: String?
    public let router: String?
    public let dnsServers: [String]
    /// `nil` for other kinds of interface.
    public let wiFi: WiFiLink?

    public init(
        interfaceName: String,
        localAddress: String?,
        ipv6Address: String?,
        router: String?,
        dnsServers: [String],
        wiFi: WiFiLink?
    ) {
        self.interfaceName = interfaceName
        self.localAddress = localAddress
        self.ipv6Address = ipv6Address
        self.router = router
        self.dnsServers = dnsServers
        self.wiFi = wiFi
    }
}
