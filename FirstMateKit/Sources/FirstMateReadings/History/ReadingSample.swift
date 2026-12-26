import Foundation

/// The part of a reading that goes into history. Every reading has this shape, so one store holds them all.
///
/// A sample from thinned history stands for several readings. Its figures are then averages, and `peaks`
/// keeps the highest values, which averaging would hide.
public struct ReadingSample: Sendable {
    public struct Peak: Sendable, Equatable {
        public let value: Double
        public let date: Date

        public init(value: Double, date: Date) {
            self.value = value
            self.date = date
        }
    }

    public let reading: ReadingID
    public let date: Date
    public let series: [SeriesID: Double]
    public let figuresByApp: [AppIdentity: Double]
    /// How many readings this sample stands for.
    public let count: Int
    /// Empty when the sample is a single reading.
    public let peaks: [SeriesID: Peak]

    public init(
        reading: ReadingID,
        date: Date,
        series: [SeriesID: Double],
        figuresByApp: [AppIdentity: Double],
        count: Int = 1,
        peaks: [SeriesID: Peak] = [:]
    ) {
        self.reading = reading
        self.date = date
        self.series = series
        self.figuresByApp = figuresByApp
        self.count = count
        self.peaks = peaks
    }
}
