import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct RecentAlertsCard: View {
    private struct RefreshTrigger: Hashable {
        let alerts: Int
        let history: Int
        let retention: HistoryRetention
    }

    private static let mostShown = 4

    @Environment(\.theme) private var theme
    @Environment(AlertCenter.self) private var alerts
    @Environment(HistoryLibrary.self) private var history

    var body: some View {
        let wording = AlertWording(voice: theme.voice)
        Card(wording.listTitle) {
            if let recent = alerts.recent {
                if recent.isEmpty {
                    Text(wording.emptyList(keeping: history.retention))
                        .font(theme.typography.label)
                        .foregroundStyle(theme.palette.secondaryInk)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    AlertList(recent.prefix(Self.mostShown).map { entry(for: $0, wording) })
                }
            }
        }
        .task(id: RefreshTrigger(alerts: alerts.revision, history: history.revision, retention: history.retention)) {
            await alerts.refreshRecent()
        }
    }

    private func entry(for alert: RaisedAlert, _ wording: AlertWording) -> AlertList.Entry {
        AlertList.Entry(
            id: alert.id,
            icon: alert.app?.icon,
            symbol: alert.kind.look.symbol,
            subject: alert.kind.look.subject,
            text: wording.summary(of: alert),
            time: alert.date.timeText
        ) { alerts.open(alert) }
    }
}
