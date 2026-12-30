import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct RaisedAlertList: View {
    @Environment(\.theme) private var theme
    @Environment(AlertCenter.self) private var center
    let alerts: [RaisedAlert]

    var body: some View {
        let wording = AlertWording(voice: theme.voice)
        AlertList(alerts.map { alert in
            AlertList.Entry(
                id: alert.id,
                icon: alert.app?.icon,
                symbol: alert.kind.look.symbol,
                subject: alert.kind.look.subject,
                text: wording.summary(of: alert),
                time: alert.date.timeText
            ) { center.open(alert) }
        })
    }
}
