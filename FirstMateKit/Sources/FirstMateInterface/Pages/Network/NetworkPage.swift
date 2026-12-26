import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let network = PageLook(title: "Network", symbol: "network", subject: .network)
}

extension Page {
    public static func network(_ live: LiveReading<NetworkReading>, processor: LiveReading<CPUReading>) -> Page {
        Page(
            id: NetworkReading.id.rawValue,
            look: .network,
            subtitle: { NetworkWording(voice: $0).subtitle },
            placement: .monitor,
            value: { live.snapshot.map { "↓ " + ByteText.rate($0.current.speed.down).text } },
            glance: .network(live)
        ) {
            LiveContent(live: live) { NetworkPage(snapshot: $0, processor: processor) }
        }
    }
}

struct NetworkPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<NetworkReading>
    let processor: LiveReading<CPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = NetworkWording(voice: theme.voice)
        PageLayout {
            PageOpening(wording.opening(for: NetworkVerdict(snapshot)))
            NetworkCards(snapshot: snapshot, wording: wording)
            NetworkChart(snapshot: snapshot, wording: wording)
            HeldWhileHidden { processor.snapshot?.current } content: { processor in
                AppTable(
                    apps: reading.apps,
                    ranking: .init(title: "Total", width: 72, value: \.total, text: ByteText.rateText),
                    details: [
                        .init(
                            id: "down", title: wording.downLabel, width: 72, isInEveryProcessList: true,
                            value: \.down, text: ByteText.rateText
                        ),
                        .init(
                            id: "up", title: wording.upLabel, width: 72, isInEveryProcessList: true,
                            value: \.up, text: ByteText.rateText
                        ),
                    ],
                    color: theme.palette.hue(of: .network),
                    processor: ProcessorUse(processor)
                )
            }
        }
    }
}
