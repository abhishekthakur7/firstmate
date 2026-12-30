import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct RecentAlertsCard: View {
    private static let mostShown = 4

    @Environment(\.theme) private var theme
    @Environment(AlertCenter.self) private var alerts
    @Environment(HistoryLibrary.self) private var history
    /// Nil in a picture, where nothing can be clicked.
    @Environment(Navigation.self) private var navigation: Navigation?

    var body: some View {
        let wording = AlertWording(voice: theme.voice)
        Card(wording.listTitle, accessory: showAll(wording)) {
            if let recent = alerts.recent {
                if recent.isEmpty {
                    Text(wording.emptyList(keeping: history.retention))
                        .font(theme.typography.label)
                        .foregroundStyle(theme.palette.secondaryInk)
                        .frame(maxWidth: .infinity)
                } else {
                    RaisedAlertList(alerts: Array(recent.prefix(Self.mostShown)))
                }
            }
        }
        .readsAlertLog()
    }

    private func showAll(_ wording: AlertWording) -> AnyView? {
        guard let navigation, let count = alerts.recent?.count, count > 0 else { return nil }
        return AnyView(
            Button(wording.showAll(count, shown: Self.mostShown)) { navigation.show(Page.alertsID) }
                .buttonStyle(PillButtonStyle())
        )
    }
}
