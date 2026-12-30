import FirstMateDesign
import FirstMateReadings
import Foundation

struct NetworkWording {
    let voice: Voice

    var subtitle: String {
        voice.pick(plain: "What is coming in and going out", terse: "Which apps download and upload")
    }

    var incomingLabel: String { voice.pick(plain: "Coming in", terse: "Downloading") }
    var outgoingLabel: String { voice.pick(plain: "Going out", terse: "Uploading") }
    var transferredTitle: String { voice.pick(plain: "Moved so far", terse: "Transferred") }
    var chartTitle: String { voice.pick(plain: "Traffic in and out", terse: "Network traffic") }
    var rankingTitle: String { "Most traffic" }
    var downLabel: String { "Down" }
    var upLabel: String { "Up" }
    var detailsTitle: String { voice.pick(plain: "Details", terse: "Details…") }
    var offlineRemark: String { voice.pick(plain: "This Mac is not connected to anything.", terse: "Not connected") }

    func opening(for verdict: NetworkVerdict) -> Opening {
        switch verdict {
        case .offline:
            ("You are offline.", "This Mac is not connected to a network.", .steady)
        case .quiet:
            ("All quiet.", "Next to nothing is coming in or going out.", .steady)
        case .light(let apps):
            ("Light traffic.", Self.credit(apps), .steady)
        case .appMovingALot(let app):
            ("\(app.name) is moving a lot of data.", "It accounts for most of the traffic.", .busy)
        case .busy:
            ("Your connection is busy.", "No single app accounts for most of the traffic.", .busy)
        }
    }

    private static func credit(_ apps: [AppIdentity]) -> String {
        switch apps.count {
        case 0: "No single app stands out."
        case 1: "\(apps[0].name) accounts for the largest part."
        default: "\(apps[0].name) and \(apps[1].name) account for the largest part."
        }
    }

    func missingNetworkName(permission: PermissionState) -> String {
        permission == .granted ? "Name not available" : "Name needs Location"
    }

    func name(of strength: WiFiLink.Strength) -> String {
        switch strength {
        case .strong: "Strong"
        case .fair: "Fair"
        case .weak: "Weak"
        }
    }

    func direction(of figures: NetworkFigures) -> String {
        let downShare = figures.total > 0 ? figures.down / figures.total : 0.5
        return switch downShare {
        case 0.8...: voice.pick(plain: "mostly coming in", terse: "Mostly down")
        case ...0.2: voice.pick(plain: "mostly going out", terse: "Mostly up")
        default: voice.pick(plain: "in and out", terse: "Down and up")
        }
    }

    func details(of connection: NetworkConnection) -> [ConnectionCard.Row] {
        var rows = [
            ConnectionCard.Row(label: "Router", value: connection.router ?? "–"),
            ConnectionCard.Row(
                label: "DNS",
                value: connection.dnsServers.isEmpty ? "–" : connection.dnsServers.joined(separator: "\n")
            ),
            ConnectionCard.Row(label: "IPv6", value: connection.ipv6Address ?? "None"),
        ]
        if let wiFi = connection.wiFi {
            let band = wiFi.bandInGHz.map { ", \($0.formatted()) GHz" } ?? ""
            rows += [
                .init(label: "Signal", value: "\(wiFi.signal.formatted()) dBm, \(name(of: wiFi.strength).lowercased())"),
                .init(label: "Link speed", value: "\(wiFi.megabitsPerSecond.formatted(.number.precision(.fractionLength(0)))) Mb/s"),
                .init(label: "Channel", value: wiFi.channel.map { "\($0)\(band)" } ?? "–"),
                .init(label: "Security", value: wiFi.security ?? "–"),
            ]
        }
        return rows
    }
}
