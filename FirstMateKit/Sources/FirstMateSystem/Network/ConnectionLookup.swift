import CoreWLAN
import FirstMateReadings
import Foundation
import SystemConfiguration

/// Describes the connection in use without making any network request.
final class ConnectionLookup {
    /// Asking the Wi-Fi hardware takes several milliseconds.
    private static let wiFiLifetime = Duration.seconds(10)

    private let store = SCDynamicStoreCreate(nil, "First Mate" as CFString, nil, nil)
    private var displayNames: [String: String] = [:]
    private var wiFi: (interface: String, link: WiFiLink?, readAt: ContinuousClock.Instant)?

    /// `nil` while the Mac is offline.
    func current() -> NetworkConnection? {
        let ipv4 = state("Global/IPv4"), ipv6 = state("Global/IPv6")
        guard let interface = (ipv4?["PrimaryInterface"] ?? ipv6?["PrimaryInterface"]) as? String else { return nil }
        let ipv6Address = Self.preferred(addresses(of: interface, "IPv6"))
        return NetworkConnection(
            interfaceName: displayName(of: interface),
            localAddress: addresses(of: interface, "IPv4").first ?? ipv6Address,
            ipv6Address: ipv6Address,
            router: (ipv4?["Router"] ?? ipv6?["Router"]) as? String,
            dnsServers: state("Global/DNS")?["ServerAddresses"] as? [String] ?? [],
            wiFi: wiFiLink(of: interface)
        )
    }

    private func state(_ key: String) -> [String: Any]? {
        SCDynamicStoreCopyValue(store, "State:/Network/\(key)" as CFString) as? [String: Any]
    }

    private func addresses(of interface: String, _ family: String) -> [String] {
        state("Interface/\(interface)/\(family)")?["Addresses"] as? [String] ?? []
    }

    /// Every interface has a link-local address (`fe80:`), so any other address says more.
    private static func preferred(_ addresses: [String]) -> String? {
        addresses.first { !$0.hasPrefix("fe80:") } ?? addresses.first
    }

    private func displayName(of interface: String) -> String {
        if let name = displayNames[interface] { return name }
        let known = (SCNetworkInterfaceCopyAll() as? [SCNetworkInterface] ?? [])
            .first { SCNetworkInterfaceGetBSDName($0) as String? == interface }
            .flatMap { SCNetworkInterfaceGetLocalizedDisplayName($0) as String? }
        let isTunnel = ["utun", "ipsec", "ppp"].contains { interface.hasPrefix($0) }
        let name = known ?? (isTunnel ? "VPN" : interface)
        displayNames[interface] = name
        return name
    }

    private func wiFiLink(of interface: String) -> WiFiLink? {
        if let wiFi, wiFi.interface == interface, .now - wiFi.readAt < Self.wiFiLifetime { return wiFi.link }
        let link = CWWiFiClient.shared().interface(withName: interface).flatMap(Self.link)
        wiFi = (interface, link, .now)
        return link
    }

    private static func link(of interface: CWInterface) -> WiFiLink? {
        // The hardware reports a signal of zero when it has none to report.
        guard interface.rssiValue() != 0 else { return nil }
        let channel = interface.wlanChannel()
        return WiFiLink(
            networkName: interface.ssid().map { .measured($0) } ?? .unavailable(.needsLocationAccess),
            signal: interface.rssiValue(),
            megabitsPerSecond: interface.transmitRate(),
            channel: channel?.channelNumber,
            bandInGHz: channel.flatMap { band(of: $0) },
            security: name(of: interface.security())
        )
    }

    private static func band(of channel: CWChannel) -> Double? {
        switch channel.channelBand {
        case .band2GHz: 2.4
        case .band5GHz: 5
        case .band6GHz: 6
        default: nil
        }
    }

    private static func name(of security: CWSecurity) -> String? {
        switch security {
        case .none: "None"
        case .WEP, .dynamicWEP: "WEP"
        case .wpaPersonal: "WPA Personal"
        case .wpaPersonalMixed: "WPA/WPA2 Personal"
        case .wpa2Personal: "WPA2 Personal"
        case .wpa3Personal: "WPA3 Personal"
        case .wpa3Transition: "WPA2/WPA3 Personal"
        case .wpaEnterprise: "WPA Enterprise"
        case .wpaEnterpriseMixed: "WPA/WPA2 Enterprise"
        case .wpa2Enterprise: "WPA2 Enterprise"
        case .wpa3Enterprise: "WPA3 Enterprise"
        case .personal: "Personal"
        case .enterprise: "Enterprise"
        case .OWE, .oweTransition: "Enhanced Open"
        default: nil
        }
    }
}
