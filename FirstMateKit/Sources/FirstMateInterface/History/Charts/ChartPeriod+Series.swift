import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension ChartPeriod {
    func series(
        _ name: String,
        _ id: SeriesID,
        color: Color,
        voice: Voice,
        format: @escaping (Double) -> String
    ) -> TimelineChart.Series {
        TimelineChart.Series(
            name: name,
            remark: summary(of: id).map { voice.range(average: format($0.average), peak: format($0.peak)) } ?? "",
            color: color,
            points: points(of: id),
            valueLabel: format
        )
    }

    /// The first of 1, 2, 4 or 8 times a power of ten that holds every value, since a rate has no natural
    /// maximum as a percentage does.
    ///
    /// - Parameter least: The lowest ceiling, so that background activity does not look like heavy use.
    func rateCeiling(over series: [SeriesID], least: Double) -> Double {
        let peak = highestValue(of: series)
        guard peak > least else { return least }
        let magnitude = pow(10, floor(log10(peak)))
        return magnitude * ([1, 2, 4, 8].first { $0 * magnitude >= peak } ?? 10)
    }

    func highestValue(of series: [SeriesID]) -> Double {
        series.flatMap(points).map(\.value).max() ?? 0
    }
}
