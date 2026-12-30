import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct MemoryCards: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<MemoryReading>
    let wording: MemoryWording

    private var reading: MemoryReading { snapshot.current }

    var body: some View {
        CardRow {
            inUse
            composition
            swap
            if let app = reading.apps.leader() { topApp(app) }
        }
    }

    private var inUse: some View {
        let used = wording.amount(reading.composition.used)
        return Card("In use") {
            Figure(
                used.number,
                unit: wording.usedUnit(used.unit, total: reading.composition.total),
                remark: wording.remark(on: MemoryVerdict(snapshot), total: reading.composition.total)
            )
            MeterBar(fraction: reading.usedPercent / 100, color: theme.palette.hue(of: .memory), height: 8)
            LabeledStatus(
                "Pressure",
                status: wording.name(of: reading.pressure),
                isProblem: reading.pressure == .high || reading.pressure == .critical
            )
            HistorySummaryReader(over: .today, of: snapshot) { summary in
                let today = summary(.today), used = today.series[.memoryUsed]
                CaptionedLines(today.coverage.title(in: wording.voice)) {
                    LabeledFigure("Average", value: used?.average.wholePercent ?? "–")
                    LabeledFigure("Peak", value: used?.peak.wholePercent ?? "–")
                }
            }
        }
    }

    private var composition: some View {
        Card(wording.compositionTitle, detail: wording.percentUsed(reading.usedPercent)) {
            Breakdown([
                part(wording.appsLabel, \.apps, theme.palette.hue(of: .memory)),
                part("Wired", \.wired, theme.palette.hue(of: .cpu)),
                part("Compressed", \.compressed, theme.palette.hue(of: .gpu)),
                part("Reserved", \.reserved, theme.palette.hue(of: .app)),
                part(wording.cachedLabel, \.cached, theme.palette.hue(of: .energy)),
                part("Free", \.free, theme.palette.track),
            ], size: .card)
        }
    }

    private func part(_ label: String, _ amount: KeyPath<MemoryComposition, Double>, _ color: Color) -> Breakdown.Part {
        let bytes = reading.composition[keyPath: amount]
        return Breakdown.Part(
            label: label,
            value: wording.amount(bytes).text,
            fraction: bytes / reading.composition.total,
            color: color
        )
    }

    private var swap: some View {
        let used = reading.swap.map { wording.amount($0.used) }
        return Card("Swap") {
            Figure(
                used?.number ?? "–",
                unit: used.map { " " + $0.unit } ?? "",
                remark: wording.swapRemark(reading.swap)
            )
            if let swap = reading.swap {
                LabeledFigure(wording.swapAllocatedLabel, value: wording.amount(swap.allocated).text)
            }
        }
    }

    private func topApp(_ usage: AppUsage<MemoryFigures>) -> some View {
        TopAppCard(
            usage: usage,
            value: usage.total.text { wording.amount($0.footprint).text },
            remark: wording.share((usage.total.value?.footprint ?? 0) / reading.composition.total),
            concern: MacConcern(MemoryVerdict(snapshot))
        )
    }
}
