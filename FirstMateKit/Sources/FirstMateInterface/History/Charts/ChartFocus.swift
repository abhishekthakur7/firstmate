import FirstMateReadings
import Foundation

/// What the window's history charts pick out. Kept from page to page, so that one app and one stretch of time can
/// be followed across readings.
struct ChartFocus: Equatable {
    var range = HistoryRange.live
    /// The app whose own line the charts draw.
    var app: AppIdentity?
    /// Marked on the charts, as the moment an alert was raised.
    var moment: Date?

    /// Shows the moment, or failing that the time since `start`, at the narrowest range that includes it, whether or
    /// not that much history is kept. With neither, the range stays.
    mutating func turn(to app: AppIdentity?, at moment: Date?, since start: Date?, now: Date) {
        self.app = app
        self.moment = moment
        guard let earliest = moment ?? start else { return }
        range = HistoryRange.allCases.first { $0.reaches(earliest, from: now) } ?? HistoryRange.allCases.last ?? range
    }

    /// For a moment that the range already shows.
    mutating func pickOut(_ app: AppIdentity?, at moment: Date) {
        self.app = app
        self.moment = moment
    }

    mutating func choose(_ range: HistoryRange, now: Date) {
        self.range = range
        if let moment, !range.reaches(moment, from: now) { self.moment = nil }
    }

    mutating func letGo() {
        app = nil
        moment = nil
    }
}

extension HistoryRange {
    fileprivate func reaches(_ moment: Date, from now: Date) -> Bool {
        shownSpan >= now.timeIntervalSince(moment)
    }
}
