import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension Glance {
    static func disk(_ live: LiveReading<DiskReading>) -> Glance {
        let label = Label(short: "DISK", name: "Disk", widestValue: "8.88 TB", widestCompactValue: "8.88T")
        return Glance(live, label: label) { snapshot, _ in
            let free = snapshot.current.startupVolume.map { ByteText.storage($0.free) }
            return Figure(
                value: free?.text ?? "–",
                compactValue: free?.compact,
                spokenValue: free.map { "\($0.spoken) free" },
                trend: trend(in: snapshot),
                isProblem: DiskVerdict(snapshot).space.isProblem
            )
        } row: { snapshot, voice in
            let free = snapshot.current.startupVolume.map { DiskWording(voice: voice).size($0.free).text }
            return Figure(
                value: free ?? "–",
                remark: free == nil ? "" : "free",
                trend: trend(in: snapshot),
                isProblem: DiskVerdict(snapshot).space.isProblem
            )
        } tab: {
            DiskTab(snapshot: $0)
        }
    }

    private static func trend(in snapshot: ReadingSnapshot<DiskReading>) -> Trend {
        snapshot.trend(of: [.diskReading, .diskWriting], least: DiskChart.lowestCeiling)
    }
}

private struct DiskTab: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<DiskReading>

    var body: some View {
        let reading = snapshot.current, volume = reading.startupVolume
        let wording = DiskWording(voice: theme.voice)
        let verdict = DiskVerdict(snapshot)
        HistorySummaryReader(over: .kept, of: snapshot) { summary in
            let kept = summary(.kept)
            PopoverCard {
                GlanceSummary(
                    value: volume.map { wording.size($0.free).text } ?? "–",
                    remark: wording.opening(for: verdict, free: nil).title,
                    context: volume.map { "free of \(wording.size($0.total).text)" } ?? "",
                    isProblem: verdict.space.isProblem,
                    stats: [
                        .init("Reading", reading.activity.map { ByteText.rateText($0.rate.reading) } ?? "–"),
                        .init("Writing", reading.activity.map { ByteText.rateText($0.rate.writing) } ?? "–"),
                        .init("Read", kept.series[.diskRead].map { wording.size($0.sum).text } ?? "–"),
                        .init("Written", kept.series[.diskWritten].map { wording.size($0.sum).text } ?? "–"),
                    ],
                    statsNote: "Read and written: \(kept.coverage.title(in: theme.voice).lowercasedFirst)"
                ) {
                    LiveChart(
                        snapshot: snapshot,
                        ceiling: { $0.rateCeiling(over: [.diskReading, .diskWriting], least: DiskChart.lowestCeiling) },
                        valueLabel: ByteText.axisRate
                    ) { period in
                        [
                            period.series(
                                "Reading", .diskReading,
                                color: theme.palette.hue(of: .disk), voice: wording.voice, format: ByteText.rateText
                            ),
                            period.series(
                                "Writing", .diskWriting,
                                color: theme.palette.secondSeries, voice: wording.voice, format: ByteText.rateText
                            ),
                        ]
                    }
                }
            }
        }
        TopApps(
            title: theme.voice.pick(plain: "Reading and writing the most", terse: "Top apps"),
            apps: reading.apps,
            value: \.total
        ) {
            ByteText.rateText($0.total)
        }
    }
}
