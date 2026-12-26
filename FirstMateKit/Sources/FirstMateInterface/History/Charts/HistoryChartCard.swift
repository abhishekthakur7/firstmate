import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// A chart with a choice of ranges and a list beside it. While the pointer is on the chart, the list shows the
/// moment under it.
struct HistoryChartCard<Value: Reading, Chart: View, Side: View>: View {
    @Environment(HistoryLibrary.self) private var history
    @State private var choice = HistoryRange.live
    @State private var loaded: ChartPeriod?
    @State private var pointedAge: TimeInterval?
    @State private var region = PointerRegion.Reference()
    private let title: String
    private let switcher: AnyView?
    private let snapshot: ReadingSnapshot<Value>
    private let chart: (ChartPeriod) -> Chart
    private let side: (ChartPeriod) -> Side

    init(
        _ title: String,
        switcher: AnyView? = nil,
        snapshot: ReadingSnapshot<Value>,
        @ViewBuilder chart: @escaping (ChartPeriod) -> Chart,
        @ViewBuilder side: @escaping (ChartPeriod) -> Side
    ) {
        self.title = title
        self.switcher = switcher
        self.snapshot = snapshot
        self.chart = chart
        self.side = side
    }

    var body: some View {
        content.task(id: HistoryRefreshTrigger(span: range.span, revision: history.revision, snapshot: snapshot)) {
            await load()
        }
    }

    @ViewBuilder private var content: some View {
        let period = period
        if period.range.isWorthDrawing(period.samples) {
            ChartCard(title, switcher: switcher, accessory: AnyView(rangeControl)) {
                chart(period).background { PointerRegion(region) }
            } side: {
                if period.pointedSample == nil {
                    side(period)
                } else {
                    // Keeps its size, so the page does not move under the pointer.
                    side(period.withoutPointer).hidden().overlay(alignment: .top) { side(period) }
                }
            }
        } else {
            Card(title, switcher: switcher, accessory: AnyView(rangeControl)) {
                ChartNotice(title: "Not enough history yet", detail: Self.explanation(for: period.range))
            }
        }
    }

    private var rangeControl: some View {
        SegmentedChoice(
            selection: Binding { range } set: { choice = $0 },
            options: HistoryRange.allCases.map { range in
                .init(range, title: range.title, obstacle: obstacle(to: range))
            }
        )
    }

    private var range: HistoryRange {
        choice.isAvailable(keeping: history.retention) ? choice : .live
    }

    /// Until a newly chosen range has been read, the previous one stays, with its own labels.
    private var period: ChartPeriod {
        let live = ChartPeriod(range: .live, end: snapshot.current.date, samples: snapshot.recent)
        var period = range == .live ? live : loaded ?? live
        period.pointedAge = Binding { region.containsPointer ? pointedAge : nil } set: { pointedAge = $0 }
        return period
    }

    private func load() async {
        let range = range, end = snapshot.current.date
        guard let span = range.span else { return loaded = nil }
        let samples = await history.samples(of: Value.id, over: span, endingAt: end)
        guard !Task.isCancelled else { return }
        loaded = ChartPeriod(range: range, end: end, samples: samples)
    }

    private func obstacle(to range: HistoryRange) -> String? {
        if range.isAvailable(keeping: history.retention) { return nil }
        return history.retention == .off
            ? "History is off. You can turn it on in Settings."
            : "First Mate keeps \(history.retention.name) of history. You can change that in Settings."
    }

    private static func explanation(for range: HistoryRange) -> String {
        let needed = Duration.seconds(range.leastRecorded)
            .formatted(.units(allowed: [.hours], width: .wide, fractionalPart: .hide(rounded: .up)))
        return "This chart appears once First Mate has recorded about \(needed)."
    }
}
