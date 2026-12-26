import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct DiskCards: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<DiskReading>
    let space: DiskVerdict.Space
    let wording: DiskWording

    private var reading: DiskReading { snapshot.current }

    var body: some View {
        CardRow {
            if let volume = reading.startupVolume { freeSpace(on: volume) }
            activity
            volumes
            topApp
        }
    }

    private func freeSpace(on volume: Volume) -> some View {
        let free = wording.size(volume.free)
        return Card(wording.freeTitle) {
            Figure(free.number, unit: wording.freeUnit(free.unit), remark: wording.remark(on: space, total: volume.total))
            meter(for: volume)
            LabeledFigure("Used", value: wording.size(volume.used).text)
            LabeledFigure(wording.purgeableLabel, value: wording.size(volume.purgeable).text)
        }
    }

    private func meter(for volume: Volume) -> some View {
        MeterBar(fraction: volume.used / max(volume.total, 1), color: theme.palette.hue(of: .disk), height: 8)
    }

    private var activity: some View {
        Card("Activity") {
            LabeledFigure("Reading", value: reading.activity.map { ByteText.rateText($0.rate.reading) } ?? "–")
            LabeledFigure("Writing", value: reading.activity.map { ByteText.rateText($0.rate.writing) } ?? "–")
            HistorySummaryReader(over: .today, of: snapshot) { summary in
                let today = summary(.today)
                CaptionedLines(today.coverage.title(in: wording.voice)) {
                    LabeledFigure("Read", value: today.series[.diskRead].map { wording.size($0.sum).text } ?? "–")
                    LabeledFigure("Written", value: today.series[.diskWritten].map { wording.size($0.sum).text } ?? "–")
                    Text("Across all apps")
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.tertiaryInk)
                }
            }
        }
    }

    private var volumes: some View {
        Card("Volumes") {
            ForEach(reading.volumes) { volume in
                VStack(alignment: .leading, spacing: 4) {
                    Text(volume.name).font(theme.typography.labelValue)
                    Text(wording.freeSpace(on: volume))
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.secondaryInk)
                    meter(for: volume)
                }
                .lineLimit(1)
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Goes by the last few minutes. Disk use comes in bursts, so the current figures would name another
    /// app with every reading.
    @ViewBuilder private var topApp: some View {
        if let busiest = AppRanking(of: snapshot.recent).leader,
           let usage = reading.apps.first(where: { $0.app == busiest.app }) {
            TopAppCard(
                usage: usage,
                value: ByteText.rateText(busiest.average),
                remark: wording.topAppRemark
            )
        }
    }
}
