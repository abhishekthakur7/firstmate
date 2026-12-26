import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let memory = PageLook(title: "Memory", symbol: "memorychip", subject: .memory)
}

extension Page {
    public static func memory(_ live: LiveReading<MemoryReading>, processor: LiveReading<CPUReading>) -> Page {
        Page(
            id: MemoryReading.id.rawValue,
            look: .memory,
            subtitle: { MemoryWording(voice: $0).subtitle },
            placement: .monitor,
            value: { live.snapshot.map { ByteText.memory($0.current.composition.used, decimals: 1).text } },
            glance: .memory(live)
        ) {
            LiveContent(live: live) { MemoryPage(snapshot: $0, processor: processor) }
        }
    }
}

struct MemoryPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<MemoryReading>
    let processor: LiveReading<CPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = MemoryWording(voice: theme.voice)
        PageLayout {
            PageOpening(wording.opening(for: MemoryVerdict(snapshot), in: reading))
            MemoryCards(snapshot: snapshot, wording: wording)
            MemoryByAppCard(apps: reading.apps, wording: wording)
            MemoryChart(snapshot: snapshot, wording: wording)
            HeldWhileHidden { processor.snapshot?.current } content: { processor in
                AppTable(
                    apps: reading.apps,
                    ranking: .init(title: "Memory", width: 82, value: \.footprint) { wording.amount($0).text },
                    details: [],
                    color: theme.palette.hue(of: .memory),
                    processor: ProcessorUse(processor)
                )
            }
        }
    }
}
