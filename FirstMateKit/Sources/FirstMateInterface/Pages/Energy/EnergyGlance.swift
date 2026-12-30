import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func energy(_ live: LiveReading<EnergyReading>) -> Glance {
        Glance(live, label: label(for: live.snapshot?.current)) { snapshot, _ in
            guard let battery = snapshot.current.battery else {
                let watts = snapshot.current.powerDraw.map(EnergyWording.wholeWatts)
                return Figure(
                    value: watts ?? "–",
                    spokenValue: watts?.replacing(" W", with: watts == "1 W" ? " watt" : " watts"),
                    trend: snapshot.trend(of: [.powerDraw], least: EnergyChart.lowestCeiling)
                )
            }
            return Figure(
                value: battery.charge.wholePercent,
                trend: snapshot.trend(of: [.batteryLevel], least: 100),
                isProblem: EnergyVerdict(snapshot).situation.isProblem
            )
        } row: { snapshot, voice in
            let battery = snapshot.current.battery
            return Figure(
                value: battery?.charge.wholePercent
                    ?? snapshot.current.powerDraw.map(EnergyWording(voice: voice).watts) ?? "–",
                remark: battery.map { remark(on: $0.activity) } ?? "",
                trend: battery == nil
                    ? snapshot.trend(of: [.powerDraw], least: EnergyChart.lowestCeiling)
                    : snapshot.trend(of: [.batteryLevel], least: 100),
                isProblem: EnergyVerdict(snapshot).situation.isProblem
            )
        } tab: {
            EnergyTab(snapshot: $0)
        }
    }

    /// It is about the battery until a reading says that there is none.
    private static func label(for reading: EnergyReading?) -> Label {
        guard let reading, reading.battery == nil else { return Label(short: "BATT", name: "Battery") }
        return Label(short: "PWR", name: "Power", widestValue: "888 W", widestCompactValue: "888 W")
    }

    private static func remark(on activity: BatteryState.Activity) -> String {
        let wording = EnergyWording(voice: .terse)
        return switch activity {
        case .draining(let time?): "~\(time.briefDuration) left"
        case .charging(let time?): "~\(time.briefDuration) to full"
        case .draining(nil), .charging(nil), .full, .holding: wording.status(of: activity).lowercasedFirst
        }
    }
}

private struct EnergyTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<EnergyReading>

    var body: some View {
        let reading = snapshot.current, battery = reading.battery
        let wording = EnergyWording(voice: theme.voice)
        let verdict = EnergyVerdict(snapshot)
        PopoverCard {
            GlanceSummary(
                value: battery?.charge.wholePercent ?? reading.powerDraw.map(wording.watts) ?? "–",
                remark: wording.opening(for: verdict).title,
                context: context(wording),
                isProblem: verdict.situation.isProblem,
                stats: stats(wording)
            ) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(wording.powerTitle)
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.secondaryInk)
                    LiveChart(
                        snapshot: snapshot,
                        ceiling: { EnergyChart.powerCeiling(above: $0.highestValue(of: [.powerDraw])) },
                        valueLabel: EnergyWording.wholeWatts
                    ) { period in
                        [period.series(
                            "Power", .powerDraw,
                            color: theme.palette.hue(of: .energy), voice: wording.voice, format: wording.watts
                        )]
                    }
                }
            }
        }
        TopApps(
            title: theme.voice.pick(plain: "Using the most power", terse: "Top apps"),
            apps: reading.apps,
            value: \.watts
        ) {
            wording.watts($0.watts)
        }
    }

    private func stats(_ wording: EnergyWording) -> [GlanceSummary.Stat] {
        let reading = snapshot.current
        let power = GlanceSummary.Stat("Power", reading.powerDraw.map(wording.watts) ?? "–")
        guard let battery = reading.battery else { return [power] }
        return [
            power,
            .init("Health", battery.health?.maximumCapacity?.wholePercent ?? "–"),
            .init("Cycles", battery.health?.cycleCount?.formatted() ?? "–"),
            .init("Temperature", battery.celsius?.temperatureText ?? "–"),
        ]
    }

    private func context(_ wording: EnergyWording) -> String {
        guard let activity = snapshot.current.battery?.activity else {
            return snapshot.current.source.map(wording.sourceName) ?? ""
        }
        let status = wording.status(of: activity)
        return switch activity {
        case .draining(let time?), .charging(let time?):
            theme.voice.pick(plain: status, terse: "\(status), ~\(time.briefDuration)")
        default: status
        }
    }
}

extension TimeInterval {
    /// "2h 40m"
    fileprivate var briefDuration: String {
        Duration.seconds(self).formatted(.units(allowed: [.hours, .minutes], width: .narrow))
    }
}
