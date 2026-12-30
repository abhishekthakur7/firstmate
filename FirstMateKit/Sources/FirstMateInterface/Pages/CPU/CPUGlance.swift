import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func cpu(_ live: LiveReading<CPUReading>) -> Glance {
        Glance(live, label: Label(short: "CPU", name: "CPU")) { snapshot, voice in
            Figure(
                value: snapshot.current.load.total.wholePercent,
                remark: voice.pick(
                    plain: "",
                    terse: "load \(CPUWording(voice: voice).oneMinuteLoad(snapshot.current.loadAverage))"
                ),
                trend: snapshot.trend(of: [.cpuTotal], least: 100),
                isProblem: CPUVerdict(snapshot).isProblem
            )
        } tab: {
            CPUTab(snapshot: $0)
        }
    }
}

private struct CPUTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<CPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = CPUWording(voice: theme.voice)
        HistorySummaryReader(over: .lastDay, of: snapshot) { summary in
            let day = summary(.lastDay)
            PopoverCard {
                GlanceSummary(
                    value: reading.load.total.wholePercent,
                    remark: wording.remark(onLoad: reading.load.total),
                    context: "\(reading.chipName), \(reading.clusters.reduce(0) { $0 + $1.cores.count }) cores",
                    isProblem: CPUVerdict(snapshot).isProblem,
                    stats: [
                        .init(wording.userLabel, reading.load.user.wholePercent),
                        .init("System", reading.load.system.wholePercent),
                        .init("Load", wording.oneMinuteLoad(reading.loadAverage)),
                        .init("Average", day.series[.cpuTotal]?.average.wholePercent ?? "–"),
                    ],
                    statsNote: "Average: \(day.coverage.title(in: theme.voice).lowercasedFirst)"
                ) {
                    LiveChart(snapshot: snapshot, ceiling: { _ in 100 }, valueLabel: \.wholePercent) { period in
                        [period.series(
                            "Total", .cpuTotal,
                            color: theme.palette.hue(of: .cpu), voice: wording.voice, format: \.wholePercent
                        )]
                    }
                }
            }
        }
        TopApps(
            title: theme.voice.pick(plain: "Working hardest, in % of one core", terse: "Top apps, % of one core"),
            apps: reading.apps,
            value: \.percent
        ) {
            $0.percent.percent(decimals: theme.metrics.figureDecimals)
        }
    }
}
