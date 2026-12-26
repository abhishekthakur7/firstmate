import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct ProcessorRanking: View {
    private struct Request: Hashable {
        let range: HistoryRange
        let end: Date
    }

    @Environment(\.theme) private var theme
    @Environment(HistoryLibrary.self) private var library
    let period: ChartPeriod
    let processor: LiveReading<CPUReading>
    /// Owned by the chart, because this view is recreated whenever the pointer enters or leaves it.
    @Binding var history: [ReadingSample]

    var body: some View {
        HeldWhileHidden { processor.snapshot?.recent } content: { recent in
            Ranking(
                title: CPUWording(voice: theme.voice).rankingTitle,
                period: ChartPeriod(
                    range: period.range,
                    end: period.end,
                    samples: period.range == .live ? recent ?? [] : history,
                    pointedAge: period.pointedAge
                ),
                voice: theme.voice,
                color: theme.palette.hue(of: .cpu)
            ) { $0.percent(decimals: theme.metrics.figureDecimals) }
        }
        .task(id: period.range == .live ? nil : Request(range: period.range, end: period.end)) {
            guard let span = period.range.span else { return }
            let samples = await library.samples(of: CPUReading.id, over: span, endingAt: period.end)
            if !Task.isCancelled { history = samples }
        }
    }
}
