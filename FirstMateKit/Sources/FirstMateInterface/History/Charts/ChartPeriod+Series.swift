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
        let line = lines[id]
        return TimelineChart.Series(
            name: name,
            remark: line.map {
                voice.range(average: format($0.summary.average), peak: format($0.summary.peak))
            } ?? "",
            color: color,
            points: line?.points ?? [],
            peaks: line?.peaks ?? [],
            valueLabel: format
        )
    }

    func rateCeiling(over series: [SeriesID], least: Double) -> Double {
        Self.rateCeiling(above: highestValue(of: series), least: least)
    }

    /// The first of 1, 2, 4 or 8 times a power of ten that holds every value, since a rate has no natural
    /// maximum as a percentage does.
    ///
    /// - Parameter least: The lowest ceiling, so that background activity does not look like heavy use.
    static func rateCeiling(above peak: Double, least: Double) -> Double {
        guard peak > least else { return least }
        let magnitude = pow(10, floor(log10(peak)))
        return magnitude * ([1, 2, 4, 8].first { $0 * magnitude >= peak } ?? 10)
    }

    /// Counts the peaks that averaging hides.
    func highestValue(of series: [SeriesID]) -> Double {
        series.compactMap { lines[$0]?.summary.peak }.max() ?? 0
    }
}
