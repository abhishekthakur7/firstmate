import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct EnergyCards: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<EnergyReading>
    let wording: EnergyWording

    private var reading: EnergyReading { snapshot.current }

    var body: some View {
        CardRow {
            if let battery = reading.battery { charge(of: battery) }
            powerDraw
            if let battery = reading.battery { health(of: battery) }
            if let app = reading.apps.leader() { topApp(app) }
        }
    }

    private func charge(of battery: BatteryState) -> some View {
        Card("Battery") {
            HStack(spacing: 12) {
                RingGauge(percent: battery.charge, color: theme.palette.hue(of: .energy))
                VStack(alignment: .leading, spacing: 2) {
                    Text(wording.status(of: battery.activity)).font(theme.typography.emphasis)
                    Text(wording.remark(on: battery.activity))
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.secondaryInk)
                }
            }
            .padding(.top, 4)
            Spacer(minLength: 4)
            sleepBlockers
        }
    }

    @ViewBuilder private var sleepBlockers: some View {
        let mostShown = 3
        let blockers = reading.sleepBlockers
        if !blockers.isEmpty {
            CaptionedLines(wording.sleepBlockersTitle) {
                ForEach(blockers.prefix(mostShown)) { blocker in
                    Text(wording.line(for: blocker))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .help(wording.line(for: blocker))
                }
                if blockers.count > mostShown {
                    Text("and \(blockers.count - mostShown) more").foregroundStyle(theme.palette.secondaryInk)
                }
            }
            .font(theme.typography.label)
        }
    }

    private var powerDraw: some View {
        HistorySummaryReader(over: .today, of: snapshot) { summary in
            let today = summary(.today), power = today.series[.powerDraw]
            Card(wording.powerTitle) {
                if let watts = reading.powerDraw {
                    Figure(
                        wording.number(watts),
                        unit: " W",
                        remark: wording.remark(onPower: watts, average: power?.average)
                    )
                } else {
                    Figure("–")
                }
                Spacer(minLength: 4)
                LabeledFigure("Source", value: reading.source.map(wording.sourceName) ?? "–")
                CaptionedLines(today.coverage.title(in: wording.voice)) {
                    LabeledFigure("Average", value: power.map { wording.watts($0.average) } ?? "–")
                    LabeledFigure("Peak", value: power.map { wording.watts($0.peak) } ?? "–")
                }
                if reading.battery == nil { sleepBlockers }
            }
        }
    }

    private func health(of battery: BatteryState) -> some View {
        Card(wording.healthTitle) {
            if let capacity = battery.health?.maximumCapacity {
                Figure(percent: capacity, remark: battery.health.map(wording.remark))
            } else {
                Figure("–", remark: battery.health.map(wording.remark))
            }
            Spacer(minLength: 4)
            VStack(spacing: 3) {
                LabeledFigure("Condition", value: battery.health?.condition.map(wording.condition) ?? "–")
                LabeledFigure(wording.cyclesLabel, value: battery.health?.cycleCount?.formatted() ?? "–")
                LabeledFigure("Temperature", value: battery.celsius?.temperatureText ?? "–")
            }
        }
    }

    private func topApp(_ usage: AppUsage<EnergyFigures>) -> some View {
        let all = reading.figuresByApp.values.reduce(0, +)
        let watts = usage.total.value?.watts ?? 0
        return TopAppCard(
            usage: usage,
            value: usage.total.text { wording.watts($0.watts) },
            remark: wording.topAppRemark(share: all > 0 ? watts / all : 0),
            concern: MacConcern(EnergyVerdict(snapshot))
        )
    }
}
