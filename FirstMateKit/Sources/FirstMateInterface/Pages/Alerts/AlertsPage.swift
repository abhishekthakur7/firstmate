import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension Page {
    static let alertsID = "alerts"

    public static func alerts() -> Page {
        Page(
            id: alertsID,
            look: PageLook(title: "Alerts", symbol: "bell", subject: .app),
            subtitle: { AlertWording(voice: $0).pageSubtitle },
            placement: .top,
            listsApps: false,
            takesNumberKey: false
        ) {
            AlertsPage()
        }
    }
}

struct AlertsPage: View {
    @Environment(\.theme) private var theme
    @Environment(AlertCenter.self) private var alerts
    @Environment(HistoryLibrary.self) private var history

    var body: some View {
        let wording = AlertWording(voice: theme.voice)
        let snoozes = alerts.snoozesInForce
        PageLayout {
            if !snoozes.isEmpty {
                Card(wording.snoozesTitle, detail: wording.snoozesNote) {
                    AlertList(snoozes.map { entry(for: $0, wording) })
                }
            }
            if let recent = alerts.recent {
                if recent.isEmpty {
                    EmptyState(mascot: .asleep, title: wording.emptyList(keeping: history.retention))
                        .padding(.top, 60)
                } else {
                    Card(wording.logTitle) { RaisedAlertList(alerts: recent) }
                }
            }
        }
        .readsAlertLog()
    }

    private func entry(for snooze: AlertSnoozes.Snooze, _ wording: AlertWording) -> AlertList.Entry {
        AlertList.Entry(
            id: snooze,
            icon: snooze.app.icon,
            symbol: snooze.kind.look.symbol,
            subject: snooze.kind.look.subject,
            text: wording.snoozeTitle(snooze),
            time: wording.snoozeEnd,
            action: TitledAction(title: wording.undoSnooze) { alerts.undo(snooze) }
        )
    }
}
