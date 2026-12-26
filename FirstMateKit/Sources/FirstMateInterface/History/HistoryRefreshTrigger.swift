import FirstMateMonitoring
import FirstMateReadings
import Foundation

/// Makes a view read history again once a minute, and whenever the span or what is saved changes. The minute
/// comes from the snapshot, which stands still while the window cannot be seen.
struct HistoryRefreshTrigger: Hashable {
    let span: TimeInterval?
    let revision: Int
    let minute: Int

    init(span: TimeInterval?, revision: Int, snapshot: ReadingSnapshot<some Reading>) {
        self.span = span
        self.revision = revision
        minute = Int(snapshot.current.date.timeIntervalSince1970 / 60)
    }
}
