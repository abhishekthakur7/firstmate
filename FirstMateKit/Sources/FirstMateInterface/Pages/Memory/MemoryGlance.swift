import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func memory(_ live: LiveReading<MemoryReading>) -> Glance {
        Glance(live, label: Label(short: "MEM", name: "Memory")) { snapshot, _ in
            Figure(
                value: snapshot.current.usedPercent.wholePercent,
                trend: snapshot.trend(of: [.memoryUsed], least: 100),
                isProblem: MemoryVerdict(snapshot).isProblem
            )
        } row: { snapshot, voice in
            let wording = MemoryWording(voice: voice), memory = snapshot.current.composition
            let used = wording.amount(memory.used)
            return Figure(
                value: voice.pick(plain: used.number, terse: used.text),
                remark: "of \(wording.wholeAmount(memory.total).text)",
                trend: snapshot.trend(of: [.memoryUsed], least: 100),
                isProblem: MemoryVerdict(snapshot).isProblem
            )
        } tab: {
            MemoryTab(snapshot: $0)
        }
    }
}

private struct MemoryTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<MemoryReading>

    var body: some View {
        let reading = snapshot.current, memory = reading.composition
        let wording = MemoryWording(voice: theme.voice)
        let verdict = MemoryVerdict(snapshot)
        PopoverCard {
            GlanceSummary(
                value: wording.amount(memory.used).text,
                remark: remark(on: verdict),
                context: context(wording),
                isProblem: verdict.isProblem,
                stats: [
                    .init(wording.appsLabel, wording.amount(memory.apps).text),
                    .init("Wired", wording.amount(memory.wired).text),
                    .init("Compressed", wording.amount(memory.compressed).text),
                    .init("Swap", reading.swap.map { wording.amount($0.used).text } ?? "–"),
                ]
            ) {
                LiveChart(snapshot: snapshot, ceiling: { _ in 100 }, valueLabel: \.wholePercent) { period in
                    [period.series(
                        wording.usedSeries, .memoryUsed,
                        color: theme.palette.hue(of: .memory), voice: wording.voice, format: \.wholePercent
                    )]
                }
            }
        }
        TopApps(
            title: theme.voice.pick(plain: "Holding the most", terse: "Top apps"),
            apps: reading.apps,
            value: \.footprint
        ) {
            wording.amount($0.footprint).text
        }
    }

    private func remark(on verdict: MemoryVerdict) -> String {
        switch verdict {
        case .comfortable: "Enough to go around."
        case .tight: "Your Mac is squeezing things to fit."
        case .short: "Nearly full. Quit an app to free some."
        case .unknown: "macOS did not say how tight it is."
        }
    }

    private func context(_ wording: MemoryWording) -> String {
        let total = "of \(wording.wholeAmount(snapshot.current.composition.total).text)"
        guard let pressure = snapshot.current.pressure else { return total }
        let name = wording.name(of: pressure)
        return theme.voice.pick(plain: "\(total), pressure \(name.lowercased())", terse: "\(name) pressure, \(total)")
    }
}
