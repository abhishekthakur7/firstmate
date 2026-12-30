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
    @Environment(Navigation.self) private var navigation

    var body: some View {
        let wording = AlertWording(voice: theme.voice)
        let snoozes = alerts.snoozesInForce
        PageLayout {
            if !snoozes.isEmpty {
                Card(wording.snoozesTitle, detail: wording.snoozesNote) {
                    AlertList(snoozes.map { entry(for: $0, wording) })
                }
            }
            if let logged = alerts.logged {
                if logged.alerts.isEmpty {
                    let reason = EmptyAlertLog(
                        rules: alerts.rules, retention: history.retention, isUnreadable: logged.isUnreadable
                    )
                    emptyState(reason, wording).padding(.top, 60)
                } else {
                    let note = logged.isUnreadable
                        ? wording.unreadableLogNote : wording.logNote(keeping: history.retention)
                    Card(wording.logTitle, detail: note) {
                        RaisedAlertList(alerts: logged.alerts)
                    }
                }
            }
        }
        .readsAlertLog()
    }

    private func emptyState(_ reason: EmptyAlertLog, _ wording: AlertWording) -> EmptyState {
        let settings = TitledAction(title: wording.openSettings) { navigation.show(Page.settingsID) }
        let action: TitledAction? = switch reason {
        case .alertsOff, .historyOff: settings
        case .unreadable, .nothingKept: nil
        }
        return EmptyState(
            mascot: .asleep,
            title: wording.emptyTitle(reason),
            detail: wording.emptyDetail(reason),
            action: action
        )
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
