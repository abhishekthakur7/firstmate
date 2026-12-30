import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// The apps that kept the processor busy while it had the temperatures of a chart. Choosing one shows its line on
/// the CPU page.
struct ProcessorRanking: View {
    private struct Request: Hashable {
        let range: HistoryRange
        let end: Date
    }

    @Environment(\.theme) private var theme
    @Environment(HistoryLibrary.self) private var library
    @Environment(Navigation.self) private var navigation
    @State private var loaded: PeriodApps?
    let period: ChartPeriod
    let processor: LiveReading<CPUReading>
    let pointer: ChartPointer
    let restingAge: TimeInterval?

    var body: some View {
        HeldWhileHidden { processor.snapshot?.recent } content: { recent in
            PeriodRanking(
                apps: shown(recent: recent ?? []),
                figure: CPUChart.appFigure(in: theme),
                pointer: pointer,
                restingAge: restingAge,
                chosen: nil
            ) { [navigation] app in
                navigation.showPage(of: CPUReading.id)
                navigation.showOnChart(app)
            }
        }
        .task(id: period.range == .live ? nil : Request(range: period.range, end: period.end)) {
            guard let span = period.range.span else { return loaded = nil }
            let excerpt = await library.samples(of: CPUReading.id, over: span, endingAt: period.end)
            if !Task.isCancelled { loaded = apps(in: excerpt) }
        }
    }

    /// Until a newly chosen range has been read, the previous one stays, with its own label.
    private func shown(recent: [ReadingSample]) -> PeriodApps {
        if period.range != .live, let loaded { return loaded }
        return PeriodApps(in: ChartPeriod(range: .live, end: period.end, samples: recent), following: nil)
    }

    private func apps(in excerpt: Excerpt<ReadingSample>) -> PeriodApps {
        PeriodApps(in: ChartPeriod(range: period.range, end: period.end, excerpt: excerpt), following: nil)
    }
}
