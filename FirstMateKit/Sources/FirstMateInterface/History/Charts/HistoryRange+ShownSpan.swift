import FirstMateMonitoring
import FirstMateReadings
import Foundation

extension HistoryRange {
    var shownSpan: TimeInterval { span ?? Monitor.liveSpan }
}
