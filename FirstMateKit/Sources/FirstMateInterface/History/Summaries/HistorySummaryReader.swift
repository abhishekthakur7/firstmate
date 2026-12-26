import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// Gives its content the averages and peaks of one or more periods. With history off, all of them cover the time
/// since First Mate opened.
struct HistorySummaryReader<Value: Reading, Content: View>: View {
    @Environment(HistoryLibrary.self) private var history
    @State private var loaded: [HistoryPeriod: PeriodSummary]
    private let periods: [HistoryPeriod]
    private let snapshot: ReadingSnapshot<Value>
    private let content: ((HistoryPeriod) -> PeriodSummary) -> Content

    /// - Parameter loaded: Set for a picture, which is drawn before history can be read.
    init(
        over periods: HistoryPeriod...,
        of snapshot: ReadingSnapshot<Value>,
        startingWith loaded: [HistoryPeriod: PeriodSummary] = [:],
        @ViewBuilder content: @escaping ((HistoryPeriod) -> PeriodSummary) -> Content
    ) {
        self.periods = periods
        self.snapshot = snapshot
        self.content = content
        _loaded = State(initialValue: loaded)
    }

    var body: some View {
        let trigger = HistoryRefreshTrigger(
            span: history.retention.span, revision: history.revision, snapshot: snapshot
        )
        content(summary).task(id: trigger) {
            let summaries = await history.summaries(of: Value.id, over: periods, at: snapshot.current.date)
            if !Task.isCancelled { loaded = summaries }
        }
    }

    private func summary(over period: HistoryPeriod) -> PeriodSummary {
        if history.retention != .off, let summary = loaded[period] { return summary }
        return PeriodSummary(
            coverage: period.coverage(
                ofReadingsFrom: nil, at: snapshot.current.date, keeping: history.retention, calendar: .current
            ),
            series: history.retention == .off ? snapshot.summaries : [:]
        )
    }
}
