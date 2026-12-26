import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let gpu = PageLook(title: "GPU", symbol: "cube", subject: .gpu)
}

extension Page {
    public static func gpu(_ live: LiveReading<GPUReading>) -> Page {
        Page(
            id: GPUReading.id.rawValue,
            look: .gpu,
            subtitle: { GPUWording(voice: $0).subtitle },
            placement: .monitor,
            value: { live.snapshot?.current.load?.wholePercent },
            glance: .gpu(live)
        ) {
            LiveContent(live: live) { GPUPage(snapshot: $0) }
        }
    }
}

struct GPUPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<GPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = GPUWording(voice: theme.voice)
        PageLayout {
            PageOpening(wording.opening(for: GPUVerdict(snapshot)))
            GPUCards(snapshot: snapshot, wording: wording)
            GPUChart(snapshot: snapshot, wording: wording)
            AppTable(
                apps: reading.apps,
                ranking: .init(title: wording.graphicsColumn, width: 82, value: \.percent) {
                    $0.percent(decimals: theme.metrics.figureDecimals)
                },
                details: [
                    .init(id: .processor, title: theme.voice.processorColumn, width: 78, value: \.cpuPercent) {
                        $0.percent(decimals: theme.metrics.figureDecimals)
                    },
                ],
                color: theme.palette.hue(of: .gpu)
            )
        }
    }
}
