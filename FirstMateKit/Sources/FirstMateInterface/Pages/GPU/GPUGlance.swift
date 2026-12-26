import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func gpu(_ live: LiveReading<GPUReading>) -> Glance {
        Glance(live, label: Label(short: "GPU", name: "GPU")) { snapshot, _ in
            Figure(
                value: snapshot.current.load?.wholePercent ?? "–",
                trend: snapshot.trend(of: [.gpuLoad], least: 100),
                isProblem: GPUVerdict(snapshot).isProblem
            )
        } tab: {
            GPUTab(snapshot: $0)
        }
    }
}

private struct GPUTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<GPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = GPUWording(voice: theme.voice)
        HistorySummaryReader(over: .kept, of: snapshot) { summary in
            let kept = summary(.kept)
            let load = kept.series[.gpuLoad]
            PopoverCard {
                GlanceSummary(
                    value: reading.load?.wholePercent ?? "–",
                    remark: reading.load.map(wording.remark) ?? "macOS does not say.",
                    context: wording.chip(name: reading.chipName, cores: reading.coreCount) ?? "",
                    isProblem: GPUVerdict(snapshot).isProblem,
                    stats: [
                        .init("Memory", reading.memory.map(wording.bytes) ?? "–"),
                        .init("Average", load?.average.wholePercent ?? "–"),
                        .init("Peak", load?.peak.wholePercent ?? "–"),
                    ],
                    statsNote: "Average and peak: \(kept.coverage.title(in: theme.voice).lowercasedFirst)"
                ) {
                    LiveChart(snapshot: snapshot, ceiling: { _ in 100 }, valueLabel: \.wholePercent) { period in
                        [period.series(
                            "Load", .gpuLoad,
                            color: theme.palette.hue(of: .gpu), voice: wording.voice, format: \.wholePercent
                        )]
                    }
                }
            }
        }
        TopApps(
            title: theme.voice.pick(plain: "Drawing the most", terse: "Top apps"),
            apps: reading.apps,
            value: \.percent
        ) {
            $0.percent.percent(decimals: theme.metrics.figureDecimals)
        }
    }
}
