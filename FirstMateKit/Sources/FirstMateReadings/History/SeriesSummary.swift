import Foundation

public struct SeriesSummary: Sendable {
    public private(set) var average: Double
    public private(set) var peak: Double
    public private(set) var peakDate: Date
    private var count: Int

    /// The total over all readings. Meaningful only for series of amounts, such as bytes since the previous
    /// reading.
    public var sum: Double { average * Double(count) }

    public init(first value: Double, at date: Date) {
        average = value
        peak = value
        peakDate = date
        count = 1
    }

    public init?(of series: SeriesID, in samples: [ReadingSample]) {
        let summaries = samples.compactMap { SeriesSummary(of: series, in: $0) }
        guard var summary = summaries.first else { return nil }
        for next in summaries.dropFirst() { summary.add(next) }
        self = summary
    }

    public init?(of series: SeriesID, in sample: ReadingSample) {
        guard let value = sample.series[series] else { return nil }
        average = value
        peak = sample.peaks[series]?.value ?? value
        peakDate = sample.peaks[series]?.date ?? sample.date
        count = sample.count
    }

    public mutating func add(_ value: Double, at date: Date) {
        add(SeriesSummary(first: value, at: date))
    }

    public mutating func add(_ other: SeriesSummary) {
        count += other.count
        average += (other.average - average) * Double(other.count) / Double(count)
        if other.peak > peak {
            peak = other.peak
            peakDate = other.peakDate
        }
    }
}
