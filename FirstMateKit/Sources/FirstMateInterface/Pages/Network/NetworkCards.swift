import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct NetworkCards: View {
    /// Bytes per second. Nearly every app exchanges a little now and then, and quitting one for that gains nothing.
    private static let leastNotableTraffic = 1_000.0

    @Environment(\.theme) private var theme
    @Environment(PermissionCenter.self) private var permissions
    let snapshot: ReadingSnapshot<NetworkReading>
    let wording: NetworkWording

    private var reading: NetworkReading { snapshot.current }

    var body: some View {
        CardRow {
            now
            transferred
            connection
            topApp
        }
    }

    private var now: some View {
        Card(wording.voice.nowTitle) {
            FlowFigures(
                incoming: flow(wording.incomingLabel, reading.speed.down, theme.palette.hue(of: .network)),
                outgoing: flow(wording.outgoingLabel, reading.speed.up, theme.palette.secondSeries)
            )
        }
    }

    private func flow(_ label: String, _ speed: Double, _ color: Color) -> FlowFigures.Flow {
        let text = ByteText.rate(speed)
        return FlowFigures.Flow(label: label, value: text.number, unit: text.unit, color: color)
    }

    private var transferred: some View {
        HistorySummaryReader(over: .today, .kept, of: snapshot) { summary in
            let today = summary(.today), kept = summary(.kept)
            let received = today.series[.networkReceived]?.sum
            let sent = today.series[.networkSent]?.sum
            let total = (received ?? 0) + (sent ?? 0)
            let text = bytesTransferred(over: today)
            Card(wording.transferredTitle) {
                Figure(
                    text?.number ?? "–",
                    unit: text.map { " " + $0.unit } ?? "",
                    remark: today.title(in: wording.voice)
                )
                Breakdown([
                    part(wording.downLabel, received, of: total, theme.palette.hue(of: .network)),
                    part(wording.upLabel, sent, of: total, theme.palette.secondSeries),
                ])
                .fixedSize(horizontal: false, vertical: true)
                // Both cover the same time until the history goes back past midnight.
                if kept.coverage != today.coverage {
                    LabeledFigure(kept.title(in: wording.voice), value: bytesTransferred(over: kept)?.text ?? "–")
                }
            }
        }
    }

    private func bytesTransferred(over period: PeriodSummary) -> ByteText? {
        let sums = [SeriesID.networkReceived, .networkSent].compactMap { period.series[$0]?.sum }
        return sums.isEmpty ? nil : ByteText.transfer(sums.reduce(0, +))
    }

    private func part(_ label: String, _ bytes: Double?, of total: Double, _ color: Color) -> Breakdown.Part {
        Breakdown.Part(
            label: label,
            value: bytes.map { ByteText.transfer($0).text } ?? "–",
            fraction: total > 0 ? (bytes ?? 0) / total : 0,
            color: color
        )
    }

    @ViewBuilder private var connection: some View {
        if let connection = reading.connection {
            ConnectionCard(
                title: "Connection",
                symbol: connection.wiFi == nil ? "network" : "wifi",
                interface: .init(label: "Interface", value: connection.interfaceName),
                network: connection.wiFi.map {
                    .init(
                        label: "Network",
                        value: $0.networkName.value
                            ?? wording.missingNetworkName(permission: permissions.state(of: .location))
                    )
                },
                networkAction: connection.wiFi.flatMap { $0.networkName.value == nil ? networkNameAction : nil },
                signal: connection.wiFi.map { wording.name(of: $0.strength) },
                address: .init(label: "Address", value: connection.localAddress ?? "–"),
                details: .init(
                    title: wording.detailsTitle,
                    rows: wording.details(of: connection),
                    note: "Read from this Mac. Nothing was looked up online."
                )
            )
        } else {
            Card("Connection") {
                Text(wording.offlineRemark)
                    .font(theme.typography.label)
                    .foregroundStyle(theme.palette.secondaryInk)
            }
        }
    }

    private var networkNameAction: TitledAction? {
        if permissions.isWaiting(for: .location) { return nil }
        return switch permissions.state(of: .location) {
        case .notAsked: .init(title: "Allow Location…") { permissions.ask(for: .location) }
        case .refused: .init(title: "Open System Settings") { permissions.openSettings(for: .location) }
        case .granted: nil
        }
    }

    @ViewBuilder private var topApp: some View {
        if let usage = reading.apps.leader(), let figures = usage.total.value, figures.total >= Self.leastNotableTraffic {
            TopAppCard(
                usage: usage,
                value: usage.total.text { ByteText.rate($0.total).text },
                remark: wording.direction(of: figures)
            )
        } else {
            Card(theme.voice.topAppTitle) {
                Text("No app stands out right now.")
                    .font(theme.typography.label)
                    .foregroundStyle(theme.palette.secondaryInk)
            }
        }
    }
}
