import FirstMateDesign
import FirstMateReadings
import SwiftUI

/// The leading apps of a whole period, or of one moment in it.
struct PeriodRanking: View {
    private static let leaderCount = 5

    @Environment(\.theme) private var theme
    let apps: PeriodApps
    let figure: AppFigure
    let pointer: ChartPointer
    /// The moment to rank while the pointer is elsewhere. Nil for the whole period.
    let restingAge: TimeInterval?
    /// Always listed, even when it is not among the leaders.
    let chosen: AppIdentity?
    let choose: (AppIdentity) -> Void

    var body: some View {
        let entries = entries(of: apps.ranking, atMost: Self.leaderCount + 1)
        let whole = ranking(figure.rankingTitle, subtitle: apps.period.subtitle(in: theme.voice), entries: entries)
        if let sample = shownSample {
            // Keeps its size, so the page does not move under the pointer.
            whole.hidden().overlay(alignment: .top) {
                ranking(
                    figure.rankingTitle,
                    subtitle: apps.period.name(of: sample.date, in: theme.voice, joinedBy: ", around "),
                    entries: self.entries(of: AppRanking(of: [sample]), atMost: max(entries.count, 1))
                )
            }
        } else {
            whole
        }
    }

    private var shownSample: ReadingSample? {
        (pointer.age ?? restingAge).flatMap(apps.period.sample(around:))
    }

    private func ranking(_ title: String, subtitle: String, entries: [Ranking.Entry]) -> Ranking {
        Ranking(
            title: title,
            subtitle: subtitle,
            entries: entries,
            color: figure.color,
            emptyText: apps.period.isUnreadable
                ? theme.voice.pick(plain: "First Mate can’t read its history.", terse: "History unreadable")
                : theme.voice.pick(plain: "No app used any.", terse: "None")
        )
    }

    private func entries(of ranking: AppRanking, atMost limit: Int) -> [Ranking.Entry] {
        let largest = ranking.entries.first?.average ?? 0
        return ranking.listed(leaders: Self.leaderCount, atMost: limit, including: chosen).map { listed in
            Ranking.Entry(
                id: listed.app,
                icon: listed.app.icon,
                name: listed.app.name,
                value: listed.average.map(figure.format) ?? "–",
                fraction: largest > 0 ? (listed.average ?? 0) / largest : 0,
                isChosen: listed.app == chosen,
                choose: { choose(listed.app) }
            )
        }
    }
}
