import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct GPUCards: View {
    private static let leastNotablePercent = 1.0

    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<GPUReading>
    let wording: GPUWording

    private var reading: GPUReading { snapshot.current }

    var body: some View {
        CardRow {
            now
            memory
            TodayCard(snapshot: snapshot, series: .gpuLoad, valueLabel: \.wholePercent)
            topApp
        }
    }

    private var now: some View {
        Card(wording.voice.nowTitle) {
            if let load = reading.load {
                Figure(percent: load, remark: wording.remark(onLoad: load))
                MeterBar(fraction: load / 100, color: theme.palette.hue(of: .gpu), height: theme.table.shareBarHeight)
            } else {
                Figure("–", remark: wording.loadUnreported)
            }
            if let chip = wording.chip(name: reading.chipName, cores: reading.coreCount) {
                Spacer(minLength: 4)
                Text(chip).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
            }
        }
    }

    private var memory: some View {
        Card("Memory") {
            CaptionedFigure(reading.memory.map(wording.bytes) ?? "–", caption: wording.graphicsMemoryCaption)
            Spacer(minLength: 4)
            CaptionedFigure(reading.neuralEngineMemory.text(wording.bytes), caption: wording.neuralEngineCaption)
        }
    }

    @ViewBuilder private var topApp: some View {
        if let usage = reading.apps.leader(), let figures = usage.total.value,
           figures.percent >= Self.leastNotablePercent {
            TopAppCard(
                usage: usage,
                value: usage.total.text { $0.percent.percent(decimals: theme.metrics.figureDecimals) },
                remark: wording.topAppRemark,
                concern: MacConcern(GPUVerdict(snapshot))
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
