import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func network(_ live: LiveReading<NetworkReading>) -> Glance {
        let label = Label(
            short: "NET", name: "Network",
            isShownBesideValue: false, widestValue: "↓ 88.8 MB ↑ 88.8 MB", widestCompactValue: "↓88.8M"
        )
        return Glance(live, label: label) { snapshot, _ in
            let down = ByteText.rate(snapshot.current.speed.down), up = ByteText.rate(snapshot.current.speed.up)
            return Figure(
                value: "↓ \(down.amount) ↑ \(up.amount)",
                compactValue: "↓\(down.compact)",
                spokenValue: "\(down.spoken) per second down, \(up.spoken) up",
                trend: trend(in: snapshot)
            )
        } row: { snapshot, voice in
            let down = ByteText.rate(snapshot.current.speed.down), up = ByteText.rate(snapshot.current.speed.up)
            return Figure(
                value: "↓ " + voice.pick(plain: down.amount, terse: down.text),
                remark: "↑ " + voice.pick(plain: up.amount, terse: up.text),
                trend: trend(in: snapshot)
            )
        } tab: {
            NetworkTab(snapshot: $0)
        }
    }

    private static func trend(in snapshot: ReadingSnapshot<NetworkReading>) -> Trend {
        snapshot.trend(of: [.networkDown, .networkUp], least: NetworkChart.lowestCeiling)
    }
}

private struct NetworkTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<NetworkReading>

    var body: some View {
        let reading = snapshot.current
        let wording = NetworkWording(voice: theme.voice)
        let verdict = NetworkVerdict(snapshot)
        HistorySummaryReader(over: .kept, of: snapshot) { summary in
            let kept = summary(.kept)
            let received = kept.series[.networkReceived]?.sum, sent = kept.series[.networkSent]?.sum
            PopoverCard {
                GlanceSummary(
                    value: "↓ \(ByteText.rate(reading.speed.down).text)",
                    remark: wording.opening(for: verdict).title,
                    context: context,
                    isProblem: false,
                    stats: [
                        .init("Received", received.map { ByteText.transfer($0).text } ?? "–"),
                        .init("Sent", sent.map { ByteText.transfer($0).text } ?? "–"),
                        .init(
                            peakLabel,
                            kept.series[.networkDown].map { ByteText.rate($0.peak).text } ?? "–"
                        ),
                    ],
                    statsNote: kept.coverage.title(in: theme.voice)
                ) {
                    LiveChart(
                        snapshot: snapshot,
                        ceiling: { $0.rateCeiling(over: [.networkDown, .networkUp], least: NetworkChart.lowestCeiling) },
                        valueLabel: ByteText.axisRate
                    ) { period in
                        [
                            period.series(
                                wording.downLabel, .networkDown,
                                color: theme.palette.hue(of: .network), voice: wording.voice, format: ByteText.rateText
                            ),
                            period.series(
                                wording.upLabel, .networkUp,
                                color: theme.palette.secondSeries, voice: wording.voice, format: ByteText.rateText
                            ),
                        ]
                    }
                }
            }
        }
        TopApps(
            title: theme.voice.pick(plain: "Moving the most", terse: "Top apps"),
            apps: reading.apps,
            value: \.total
        ) {
            ByteText.rate($0.total).text
        }
    }

    private var peakLabel: String { theme.voice.pick(plain: "Fastest ↓", terse: "Peak ↓") }

    private var context: String {
        let up = "↑ \(ByteText.rate(snapshot.current.speed.up).text)"
        return "\(up), \(snapshot.current.connection?.interfaceName ?? "offline")"
    }
}
