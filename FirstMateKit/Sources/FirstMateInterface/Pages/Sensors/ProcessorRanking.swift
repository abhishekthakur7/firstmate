import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct ProcessorRanking: View {
    @Environment(\.theme) private var theme
    let period: ChartPeriod
    let processor: LiveReading<CPUReading>
    /// The processor's samples for a period other than the live one. Nil until they have been read.
    let history: [ReadingSample]?

    var body: some View {
        if period.range == .live {
            HeldWhileHidden { processor.snapshot?.recent } content: { ranking(of: $0 ?? []) }
        } else if let history {
            ranking(of: history)
        } else {
            Ranking(
                title: title,
                subtitle: period.subtitle(in: theme.voice),
                entries: [],
                color: color,
                emptyText: "Reading history…"
            )
        }
    }

    private var title: String { CPUWording(voice: theme.voice).rankingTitle }
    private var color: Color { theme.palette.hue(of: .cpu) }

    private func ranking(of samples: [ReadingSample]) -> Ranking {
        Ranking(
            title: title,
            period: ChartPeriod(range: period.range, end: period.end, samples: samples, pointedAge: period.pointedAge),
            voice: theme.voice,
            color: color
        ) { $0.percent(decimals: theme.metrics.figureDecimals) }
    }
}
