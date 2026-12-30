import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct CPUCards: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<CPUReading>
    let wording: CPUWording

    private var reading: CPUReading { snapshot.current }

    var body: some View {
        CardRow {
            now
            today
            cores
            if let app = reading.apps.leader() { topApp(app) }
        }
    }

    private var now: some View {
        Card(wording.voice.nowTitle) {
            Figure(percent: reading.load.total, remark: wording.remark(onLoad: reading.load.total))
            Breakdown([
                part(wording.userLabel, reading.load.user, theme.palette.hue(of: .cpu)),
                part("System", reading.load.system, theme.palette.secondSeries),
            ])
        }
    }

    private func part(_ label: String, _ percent: Double, _ color: Color) -> Breakdown.Part {
        Breakdown.Part(label: label, value: percent.wholePercent, fraction: percent / 100, color: color)
    }

    private var today: some View {
        TodayCard(
            snapshot: snapshot,
            series: .cpuTotal,
            supplement: .init(
                label: wording.loadLabel,
                value: wording.loadAverages(reading.loadAverage),
                note: wording.loadNote
            ),
            valueLabel: \.wholePercent
        )
    }

    private var cores: some View {
        let givesTopSpeeds = reading.clusters.contains { $0.topSpeedInGHz != nil }
        return Card(
            "Cores", detail: wording.coresDetail(chipName: reading.chipName, givesTopSpeeds: givesTopSpeeds)
        ) {
            CoreBars(reading.clusters.enumerated().map { index, cluster in
                CoreBars.Group(
                    id: index,
                    name: wording.coreLabel(cluster.kind, count: cluster.cores.count),
                    color: color(of: cluster.kind),
                    levels: cluster.cores.map { $0.total / 100 }
                )
            })
            VStack(spacing: 3) {
                ForEach(reading.clusters, id: \.kind) { cluster in
                    LabeledFigure(
                        wording.coreLabel(cluster.kind, count: cluster.cores.count),
                        value: cluster.topSpeedInGHz.map(wording.topSpeed) ?? "",
                        marker: theme.metrics.marksCoreGroups ? color(of: cluster.kind) : nil
                    )
                }
            }
        }
    }

    private func color(of kind: CoreCluster.Kind) -> Color {
        kind == .performance ? theme.palette.hue(of: .cpu) : theme.palette.secondGroup
    }

    private func topApp(_ usage: AppUsage<CPUFigures>) -> some View {
        TopAppCard(
            usage: usage,
            value: usage.total.text { $0.percent.percent(decimals: theme.metrics.figureDecimals) },
            remark: wording.coresUsed(usage.total.value?.percent ?? 0),
            concern: MacConcern(CPUVerdict(snapshot))
        )
    }
}
