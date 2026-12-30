import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct TopAppsTodayCard: View {
    let cpu: LiveReading<CPUReading>
    /// Read in advance for a picture, which is drawn before a view could load it.
    var loaded: TopAppsToday?

    /// The minute comes from the snapshot, which stands still while the window cannot be seen.
    var body: some View {
        HeldWhileHidden {
            cpu.snapshot.map { Int($0.current.date.timeIntervalSince1970 / 60) }
        } content: { minute in
            LeadersCard(minute: minute, startingWith: loaded)
        }
    }
}

/// Apart from the card, so that a new reading redraws nothing until the minute changes.
private struct LeadersCard: View {
    private struct RefreshTrigger: Hashable {
        let minute: Int?
        let revision: Int
        let retention: HistoryRetention
    }

    private static let minutesBetweenRefreshes = 5
    private static let youngDay: TimeInterval = 600

    @Environment(\.theme) private var theme
    @Environment(HistoryLibrary.self) private var history
    /// Nil in a picture, where nothing can be clicked.
    @Environment(Navigation.self) private var navigation: Navigation?
    @State private var topApps: TopAppsToday?
    private let minute: Int?

    init(minute: Int?, startingWith topApps: TopAppsToday?) {
        self.minute = minute
        _topApps = State(initialValue: topApps)
    }

    var body: some View {
        let wording = OverviewWording(voice: theme.voice)
        Card(
            wording.topAppsTitle(over: topApps?.coverage ?? .today),
            detail: listsAmounts ? wording.topAppsDetail : nil
        ) {
            Group {
                if let topApps {
                    if topApps.entries.isEmpty {
                        Text(wording.noTopApps(over: topApps.coverage))
                            .font(theme.typography.label)
                            .foregroundStyle(theme.palette.secondaryInk)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        LeaderLines(topApps.entries.map { line(for: $0, since: topApps.beginning, wording) })
                    }
                } else {
                    Color.clear
                }
            }
            .frame(minHeight: theme.table.rowHeight * CGFloat(TopAppsToday.Measure.allCases.count), alignment: .top)
        }
        .task(id: trigger) {
            let latest = await TopAppsToday(from: history, at: .now)
            if !Task.isCancelled { topApps = latest }
        }
    }

    private var listsAmounts: Bool {
        topApps?.entries.contains { $0.estimatedTotal != nil } == true
    }

    private var trigger: RefreshTrigger {
        RefreshTrigger(
            minute: minute.map { isDayYoung(at: $0) ? $0 : $0 - $0 % Self.minutesBetweenRefreshes },
            revision: history.revision,
            retention: history.retention
        )
    }

    /// The day's figures move slowly, except in its first minutes and those after the first launch.
    private func isDayYoung(at minute: Int) -> Bool {
        guard history.retention != .off, let topApps else { return false }
        guard let beginning = topApps.beginning else { return true }
        return TimeInterval(minute * 60) - beginning.timeIntervalSince1970 < Self.youngDay
    }

    private func line(for entry: TopAppsToday.Entry, since beginning: Date?, _ wording: OverviewWording)
        -> LeaderLines.Line
    {
        LeaderLines.Line(
            label: wording.name(of: entry.measure),
            icon: entry.app.icon,
            name: entry.app.name,
            figure: wording.figure(of: entry, percentDecimals: theme.metrics.figureDecimals),
            choose: navigation.map { navigation in
                {
                    navigation.show(
                        ChartDestination(reading: entry.measure.reading, app: entry.app, since: beginning)
                    )
                }
            }
        )
    }
}
