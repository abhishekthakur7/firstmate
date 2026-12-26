import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let cpu = PageLook(title: "CPU", symbol: "cpu", subject: .cpu)
}

extension Page {
    public static func cpu(_ live: LiveReading<CPUReading>) -> Page {
        Page(
            id: CPUReading.id.rawValue,
            look: .cpu,
            subtitle: { CPUWording(voice: $0).subtitle },
            placement: .monitor,
            value: { live.snapshot?.current.load.total.wholePercent },
            glance: .cpu(live)
        ) {
            LiveContent(live: live) { CPUPage(snapshot: $0) }
        }
    }
}

struct CPUPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<CPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = CPUWording(voice: theme.voice)
        PageLayout {
            PageOpening(wording.opening(for: CPUVerdict(snapshot)))
            CPUCards(snapshot: snapshot, wording: wording)
            CPUChart(snapshot: snapshot, wording: wording)
            AppTable(
                apps: reading.apps,
                ranking: .init(title: wording.voice.processorColumn, width: 82, value: \.percent) {
                    $0.percent(decimals: theme.metrics.figureDecimals)
                },
                details: [
                    .init(id: "time", title: "CPU time", width: 78, value: \.time, text: \.clockText),
                    .init(id: "threads", title: "Threads", width: 64, value: { $0.threads.map(Double.init) }) {
                        $0.formatted()
                    },
                ],
                color: theme.palette.hue(of: .cpu)
            )
        }
    }
}
