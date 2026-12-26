import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension Ranking {
    /// The leading apps of the whole period, or of the moment under the pointer.
    init(title: String, period: ChartPeriod, voice: Voice, color: Color, format: (Double) -> String) {
        let moment = period.pointedSample
        self.init(
            title: moment == nil ? title : "Busiest at that moment",
            subtitle: moment.map { period.name(of: $0.date, in: voice, joinedBy: ", around ") }
                ?? period.subtitle(in: voice),
            entries: Self.leaders(in: moment.map { [$0] } ?? period.samples, format: format),
            color: color,
            emptyText: voice.pick(plain: "No app was doing anything.", terse: "No app activity")
        )
    }

    private static func leaders(in samples: [ReadingSample], format: (Double) -> String) -> [Entry] {
        let leaders = AppRanking(of: samples).entries.prefix(5)
        let largest = leaders.first?.average ?? 0
        return leaders.map { leader in
            Entry(
                id: leader.app,
                icon: leader.app.icon,
                name: leader.app.name,
                value: format(leader.average),
                fraction: largest > 0 ? leader.average / largest : 0
            )
        }
    }
}
