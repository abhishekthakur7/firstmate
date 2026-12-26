import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let disk = PageLook(title: "Disk", symbol: "internaldrive", subject: .disk)
}

extension Page {
    public static func disk(_ live: LiveReading<DiskReading>, processor: LiveReading<CPUReading>) -> Page {
        Page(
            id: DiskReading.id.rawValue,
            look: .disk,
            subtitle: { DiskWording(voice: $0).subtitle },
            placement: .monitor,
            value: { live.snapshot?.current.startupVolume.map { ByteText.storage($0.free).text } },
            glance: .disk(live)
        ) {
            LiveContent(live: live) { DiskPage(snapshot: $0, processor: processor) }
        }
    }
}

struct DiskPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<DiskReading>
    let processor: LiveReading<CPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = DiskWording(voice: theme.voice)
        let verdict = DiskVerdict(snapshot)
        PageLayout {
            PageOpening(wording.opening(for: verdict, free: reading.startupVolume?.free))
            DiskCards(snapshot: snapshot, space: verdict.space, wording: wording)
            DiskChart(snapshot: snapshot, wording: wording)
            HeldWhileHidden { processor.snapshot?.current } content: { processor in
                AppTable(
                    apps: reading.apps,
                    ranking: .init(title: "Total", width: 72, value: \.total, text: ByteText.rateText),
                    details: [
                        .init(
                            id: "reading", title: wording.readingLabel, width: 72, isInEveryProcessList: true,
                            value: \.reading, text: ByteText.rateText
                        ),
                        .init(
                            id: "writing", title: wording.writingLabel, width: 72, isInEveryProcessList: true,
                            value: \.writing, text: ByteText.rateText
                        ),
                    ],
                    color: theme.palette.hue(of: .disk),
                    processor: ProcessorUse(processor)
                )
            }
        }
    }
}
