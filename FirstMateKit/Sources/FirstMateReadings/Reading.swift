import Foundation

/// The state of one part of the Mac, such as its CPU, at one moment.
public protocol Reading: Sendable {
    static var id: ReadingID { get }
    var date: Date { get }
    /// The figures saved to history.
    var series: [SeriesID: Double] { get }
    /// The figure by which this reading ranks apps, for each app.
    var figuresByApp: [AppIdentity: Double] { get }
}

extension Reading {
    public var sample: ReadingSample {
        ReadingSample(reading: Self.id, date: date, series: series, figuresByApp: figuresByApp)
    }
}
