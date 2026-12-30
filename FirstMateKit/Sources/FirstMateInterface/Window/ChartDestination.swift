import FirstMateReadings
import Foundation

/// A reading's page with its chart turned to an app, a moment, or both.
public struct ChartDestination {
    let reading: ReadingID
    let app: AppIdentity?
    let moment: Date?
    /// When the figures that named the app begin. Without a moment, the chart goes back that far.
    let start: Date?

    init(reading: ReadingID, app: AppIdentity?, moment: Date? = nil, since start: Date? = nil) {
        self.reading = reading
        self.app = app
        self.moment = moment
        self.start = start
    }
}
