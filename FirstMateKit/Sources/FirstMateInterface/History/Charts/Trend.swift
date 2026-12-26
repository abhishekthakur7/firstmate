import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// The shape of a reading's last few minutes, for places with no room for a scale.
struct Trend {
    /// Oldest first.
    let points: [TimelineChart.Point]
    let ceiling: Double

    /// From 0 to 1.
    var levels: [Double] { points.map { $0.value / ceiling } }

    func sparkline(color: Color) -> Sparkline {
        Sparkline(points: points, span: Monitor.liveSpan, ceiling: ceiling, color: color)
    }
}

extension ReadingSnapshot {
    /// - Parameter least: The lowest ceiling, so that an idle Mac looks idle.
    func trend(of series: [SeriesID], least: Double) -> Trend {
        let points = recent.compactMap { sample -> TimelineChart.Point? in
            let values = series.compactMap { sample.series[$0] }
            guard !values.isEmpty else { return nil }
            return TimelineChart.Point(age: current.date.timeIntervalSince(sample.date), value: values.reduce(0, +))
        }
        return Trend(points: points, ceiling: max(points.map(\.value).max() ?? 0, least))
    }
}
