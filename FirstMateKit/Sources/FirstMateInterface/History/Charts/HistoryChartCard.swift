import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// A chart with a choice of ranges and a list beside it. While the pointer is on the chart, the list shows the
/// moment under it.
///
/// Its body works out everything that depends on the samples, so it must not depend on the pointer.
struct HistoryChartCard<Value: Reading>: View {
    private enum Side {
        /// The reading's apps, one of which can be picked out to have its own line drawn.
        case apps(AppFigure)
        case other((ChartPeriod, ChartPointer, TimeInterval?) -> AnyView)
    }

    @Environment(\.theme) private var theme
    @Environment(HistoryLibrary.self) private var history
    @Environment(Navigation.self) private var navigation
    @Environment(AlertCenter.self) private var alerts
    @State private var loaded: PeriodApps?
    @State private var pointer = ChartPointer()
    private let title: String
    private let switcher: AnyView?
    private let snapshot: ReadingSnapshot<Value>
    private let side: Side
    private let unavailable: String?
    private let figures: (ChartPeriod) -> ChartFigures

    /// - Parameter unavailable: Said when this Mac gives no figures for the chart. Nil for a reading that always has
    ///   them.
    init(
        _ title: String,
        switcher: AnyView? = nil,
        snapshot: ReadingSnapshot<Value>,
        apps: AppFigure,
        unavailable: String? = nil,
        figures: @escaping (ChartPeriod) -> ChartFigures
    ) {
        self.title = title
        self.switcher = switcher
        self.snapshot = snapshot
        side = .apps(apps)
        self.unavailable = unavailable
        self.figures = figures
    }

    /// For a reading that has no figures by app.
    ///
    /// - Parameter side: Also gets the age of the sample to show while the pointer is elsewhere, if there is one.
    init(
        _ title: String,
        snapshot: ReadingSnapshot<Value>,
        unavailable: String? = nil,
        figures: @escaping (ChartPeriod) -> ChartFigures,
        @ViewBuilder side: @escaping (ChartPeriod, ChartPointer, TimeInterval?) -> some View
    ) {
        self.title = title
        switcher = nil
        self.snapshot = snapshot
        self.side = .other { AnyView(side($0, $1, $2)) }
        self.unavailable = unavailable
        self.figures = figures
    }

    var body: some View {
        let refresh = HistoryRefreshTrigger(span: range.span, revision: history.revision, snapshot: snapshot)
        content(shown)
            .task(id: refresh) { await load() }
            .onChange(of: followedApp) { loaded = loaded?.following(followedApp) }
            .readsAlertLog()
            .containerValue(\.isRevealedOnRequest, true)
    }

    @ViewBuilder private func content(_ apps: PeriodApps) -> some View {
        let period = apps.period
        // Worked out here for both the chart and the list, so that they show the same moment.
        let restingAge = navigation.chart.moment.flatMap(period.sampleAge)
        let accessory = accessory(restingAge: restingAge, in: period)
        let picksOut = restingAge != nil || followedApp != nil
        if let unavailable, period.samples.isEmpty, snapshot.current.series.isEmpty {
            notice(.asleep, "Not available on this Mac", unavailable, accessory: accessory)
        } else if period.range.isWorthDrawing(period.samples) || picksOut && !period.samples.isEmpty {
            ChartCard(title, switcher: switcher, accessory: accessory) {
                chart(apps, restingAge: restingAge)
            } side: {
                sideView(apps, restingAge: restingAge)
            }
        } else if period.isUnreadable {
            notice(
                .asleep, "First Mate can’t read its history", Self.recoveryFromUnreadableHistory, accessory: accessory
            )
        } else {
            notice(
                .gathering, "Not enough history yet", Self.explanation(for: period.range), accessory: accessory
            )
        }
    }

    private func notice(
        _ mascot: MascotState, _ title: String, _ detail: String, accessory: AnyView
    ) -> some View {
        Card(self.title, switcher: switcher, accessory: accessory) {
            ChartNotice(mascot: mascot, title: title, detail: detail)
        }
    }

    @ViewBuilder private func chart(_ apps: PeriodApps, restingAge: TimeInterval?) -> some View {
        if case .apps(let figure) = side, let line = apps.line, line.app == followedApp {
            if apps.hasLineToDraw {
                chart(ChartFigures(line, as: figure, voice: theme.voice), over: apps.period, restingAge: restingAge)
            } else {
                ChartNotice(
                    mascot: .asleep,
                    title: "\(line.app.name) is not on this chart",
                    detail: Self.absence(from: apps.period.range)
                )
            }
        } else {
            chart(figures(apps.period), over: apps.period, restingAge: restingAge)
        }
    }

    private func chart(
        _ figures: ChartFigures, over period: ChartPeriod, restingAge: TimeInterval?
    ) -> some View {
        TimelineChart(
            series: figures.series,
            period: period,
            ceiling: figures.ceiling,
            voice: theme.voice,
            valueLabel: figures.valueLabel,
            marks: marks(on: period),
            restingAge: restingAge,
            onPoint: { [pointer] in pointer.age = $0 }
        )
        .background { PointerRegion(pointer.region) }
    }

    private func marks(on period: ChartPeriod) -> [TimelineChart.Mark] {
        period.marks(
            for: alerts.logged?.contents ?? [],
            about: Value.id,
            choosing: navigation.chart,
            in: theme.voice
        ) { [navigation] alert in
            navigation.chart.pickOut(alert.app, at: alert.date)
        }
    }

    @ViewBuilder private func sideView(_ apps: PeriodApps, restingAge: TimeInterval?) -> some View {
        switch side {
        case .apps(let figure):
            PeriodRanking(
                apps: apps,
                figure: figure,
                pointer: pointer,
                restingAge: restingAge,
                chosen: followedApp
            ) { app in
                refocus(in: apps.period) { $0.app = $0.app == app ? nil : app }
            }
        case .other(let side):
            side(apps.period, pointer, restingAge)
        }
    }

    private func accessory(restingAge: TimeInterval?, in period: ChartPeriod) -> AnyView {
        AnyView(HStack(spacing: 8) {
            if followedApp != nil {
                Button("Whole Mac") { refocus(in: period) { $0.letGo() } }.buttonStyle(PillButtonStyle())
            } else if restingAge != nil {
                Button("Clear Moment") { refocus(in: period) { $0.moment = nil } }.buttonStyle(PillButtonStyle())
            }
            SegmentedChoice(
                selection: Binding { range } set: { navigation.chart.choose($0, now: .now) },
                options: HistoryRange.allCases.map { range in
                    .init(range, title: range.title, obstacle: obstacle(to: range))
                }
            )
        })
    }

    /// A range with too little recorded is drawn only for what the focus picks out on this chart. Once that is let
    /// go, the chart goes back to the live range and does not turn into a notice.
    private func refocus(in period: ChartPeriod, _ change: (inout ChartFocus) -> Void) {
        var focus = navigation.chart
        change(&focus)
        let followsApp = if case .apps = side { focus.app != nil } else { false }
        if !followsApp, focus.moment == nil, !period.range.isWorthDrawing(period.samples) { focus.range = .live }
        navigation.chart = focus
    }

    private var range: HistoryRange {
        let choice = navigation.chart.range
        return choice.isAvailable(keeping: history.retention) ? choice : .live
    }

    private var followedApp: AppIdentity? {
        if case .apps = side { navigation.chart.app } else { nil }
    }

    /// Until a newly chosen range has been read, the previous one stays, with its own labels.
    private var shown: PeriodApps {
        if range != .live, let loaded { return loaded }
        let live = ChartPeriod(range: .live, end: snapshot.current.date, samples: snapshot.recent)
        return PeriodApps(in: live, following: followedApp)
    }

    private func load() async {
        let range = range, end = snapshot.current.date
        guard let span = range.span else { return loaded = nil }
        let excerpt = await history.samples(of: Value.id, over: span, endingAt: end)
        guard !Task.isCancelled else { return }
        loaded = PeriodApps(in: ChartPeriod(range: range, end: end, excerpt: excerpt), following: followedApp)
    }

    private func obstacle(to range: HistoryRange) -> String? {
        if range.isAvailable(keeping: history.retention) { return nil }
        return history.retention == .off
            ? "History is off. You can turn it on in Settings."
            : "First Mate keeps \(history.retention.name) of history. You can change that in Settings."
    }

    private static var recoveryFromUnreadableHistory: String {
        "Live readings still work, and First Mate will try again. "
            + "If this lasts, you can clear history in Settings to start a new one. "
            + "That deletes every saved reading and recent alert."
    }

    private static func explanation(for range: HistoryRange) -> String {
        let needed = Duration.seconds(range.leastRecorded)
            .formatted(.units(allowed: [.hours], width: .wide, fractionalPart: .hide(rounded: .up)))
        return "This chart needs about \(needed) of readings from the last \(range.name). "
            + "First Mate records only while it is running and the Mac is awake."
    }

    private static func absence(from range: HistoryRange) -> String {
        range == .live
            ? "First Mate has no figures for it in the last \(range.name)."
            : "History keeps only the apps that used the most, "
                + "and it has not saved this one in the last \(range.name)."
    }
}
