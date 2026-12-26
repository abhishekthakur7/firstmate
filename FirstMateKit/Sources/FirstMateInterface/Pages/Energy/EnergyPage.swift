import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let energy = PageLook(title: "Energy", symbol: "bolt", subject: .energy)
}

extension Page {
    public static func energy(_ live: LiveReading<EnergyReading>) -> Page {
        Page(
            id: EnergyReading.id.rawValue,
            look: .energy,
            subtitle: { EnergyWording(voice: $0).subtitle },
            placement: .monitor,
            value: {
                guard let reading = live.snapshot?.current else { return nil }
                return reading.battery?.charge.wholePercent
                    ?? reading.powerDraw.map(EnergyWording.wholeWatts)
            },
            glance: .energy(live)
        ) {
            LiveContent(live: live) { EnergyPage(snapshot: $0) }
        }
    }
}

struct EnergyPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<EnergyReading>

    var body: some View {
        let reading = snapshot.current
        let wording = EnergyWording(voice: theme.voice)
        PageLayout {
            PageOpening(wording.opening(for: EnergyVerdict(snapshot)))
            EnergyCards(snapshot: snapshot, wording: wording)
            EnergyChart(snapshot: snapshot, wording: wording)
            AppTable(
                apps: reading.apps,
                ranking: .init(title: "Power", width: 82, value: \.watts, text: wording.watts),
                details: [
                    .init(id: .processor, title: theme.voice.processorColumn, width: 78, value: \.cpuPercent) {
                        $0.percent(decimals: theme.metrics.figureDecimals)
                    },
                ],
                color: theme.palette.hue(of: .energy),
                condition: { reading.state(of: $0).map(wording.badge) }
            )
        }
    }
}
