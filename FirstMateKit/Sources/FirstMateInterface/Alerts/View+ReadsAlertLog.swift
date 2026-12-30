import FirstMateReadings
import SwiftUI

extension View {
    /// Reads the alert log when the view appears, and again whenever its contents may have changed.
    func readsAlertLog() -> some View {
        modifier(AlertLogReading())
    }
}

private struct AlertLogReading: ViewModifier {
    private struct Trigger: Hashable {
        let alerts: Int
        let history: Int
        let retention: HistoryRetention
    }

    @Environment(AlertCenter.self) private var alerts
    @Environment(HistoryLibrary.self) private var history

    func body(content: Content) -> some View {
        content.task(
            id: Trigger(alerts: alerts.revision, history: history.revision, retention: history.retention)
        ) {
            await alerts.refreshRecent()
        }
    }
}
