import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension AlertNotice {
    init(_ alert: RaisedAlert, theme: any Theme) {
        let wording = AlertWording(voice: theme.voice)
        let picture = theme.alertPicture(
            mascot: alert.kind == .busyProcessor ? .busy : .struggling,
            app: alert.app?.largeIcon
        )
        self.init(
            id: alert.id,
            title: wording.title(of: alert),
            body: wording.detail(of: alert),
            picture: picture.flatMap {
                Picture(of: $0.resizable().scaledToFit().frame(width: 128, height: 128), in: .light)?.png
            },
            kind: alert.kind,
            app: alert.app,
            buttons: wording.buttons(for: alert)
        )
    }
}
