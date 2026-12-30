import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func sensors(_ live: LiveReading<SensorReading>) -> Glance {
        Glance(live, label: label(isEstimate: live.snapshot?.current.processor?.isEstimate ?? false)) {
            snapshot, voice in
            let processor = snapshot.current.processor
            return Figure(
                value: processor.map(SensorWording(voice: voice).temperature) ?? "–",
                spokenValue: processor.map { ($0.isEstimate ? "about " : "") + $0.celsius.temperatureText },
                trend: snapshot.trend(of: [.processorTemperature], least: 100),
                isProblem: SensorVerdict(snapshot).isProblem
            )
        } tab: {
            SensorTab(snapshot: $0)
        }
    }

    private static func label(isEstimate: Bool) -> Label {
        let widest = isEstimate ? "~100°" : "100°"
        return Label(short: "TEMP", name: "CPU temperature", widestValue: widest, widestCompactValue: widest)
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
