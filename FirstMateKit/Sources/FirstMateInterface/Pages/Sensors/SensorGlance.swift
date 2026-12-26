import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func sensors(_ live: LiveReading<SensorReading>) -> Glance {
        let label = Label(short: "TEMP", name: "CPU temperature", widestValue: "100°", widestCompactValue: "100°")
        return Glance(live, label: label) { snapshot, voice in
            Figure(
                value: snapshot.current.processor.map(SensorWording(voice: voice).temperature) ?? "–",
                trend: snapshot.trend(of: [.processorTemperature], least: 100),
                isProblem: SensorVerdict(snapshot).isProblem
            )
        } tab: {
            SensorTab(snapshot: $0)
        }
    }
}

private struct SensorTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<SensorReading>

    var body: some View {
        let reading = snapshot.current
        let wording = SensorWording(voice: theme.voice)
        let verdict = SensorVerdict(snapshot)
        PopoverCard {
            GlanceSummary(
                value: reading.processor.map(wording.temperature) ?? "–",
                remark: wording.opening(for: verdict, in: reading).title,
                context: wording.context(for: verdict, in: reading),
                isProblem: verdict.isProblem,
                stats: stats(wording)
            ) {
                LiveChart(
                    snapshot: snapshot,
                    ceiling: SensorChart.ceiling,
                    valueLabel: \.temperatureText
                ) { period in
                    [period.series(
                        wording.seriesName, .processorTemperature,
                        color: theme.palette.hue(of: .sensors), voice: wording.voice, format: \.temperatureText
                    )]
                }
            }
        }
    }

    private func stats(_ wording: SensorWording) -> [GlanceSummary.Stat] {
        let temperatures = [TemperatureSensor.Part.graphics, .storage, .battery].compactMap { part in
            snapshot.current.temperatures.first { $0.part == part }.map {
                GlanceSummary.Stat(wording.name(of: $0.part), wording.temperature($0))
            }
        }
        let fastest = snapshot.current.fans.max { $0.speed < $1.speed }.map { fan in
            let speed = wording.speed(of: fan)
            return GlanceSummary.Stat("Fans", speed.value + speed.unit)
        }
        return temperatures + [fastest].compactMap(\.self)
    }
}
