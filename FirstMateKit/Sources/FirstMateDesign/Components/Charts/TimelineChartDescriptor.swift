import Accessibility
import SwiftUI

/// Lets VoiceOver play a chart as sound and step through its points.
struct TimelineChartDescriptor: AXChartDescriptorRepresentable {
    let title: String
    let series: [TimelineChart.Series]
    let span: TimeInterval
    let ceiling: Double
    let valueLabel: (Double) -> String

    func makeChartDescriptor() -> AXChartDescriptor {
        AXChartDescriptor(title: title, summary: nil, xAxis: timeAxis, yAxis: valueAxis, series: lines)
    }

    /// The default does nothing, which would leave a live chart at its first readings.
    func updateChartDescriptor(_ descriptor: AXChartDescriptor) {
        descriptor.title = title
        descriptor.xAxis = timeAxis
        descriptor.yAxis = valueAxis
        descriptor.series = lines
    }

    /// Ages are negated because an axis runs from its lower bound to its upper.
    private var timeAxis: AXNumericDataAxisDescriptor {
        AXNumericDataAxisDescriptor(title: "Time", range: -span...0, gridlinePositions: []) { time in
            let age = Duration.seconds((-time).rounded())
            guard age > .zero else { return "Now" }
            return age.formatted(
                .units(allowed: [.days, .hours, .minutes, .seconds], width: .wide, maximumUnitCount: 2)
            ) + " ago"
        }
    }

    private var valueAxis: AXNumericDataAxisDescriptor {
        AXNumericDataAxisDescriptor(
            title: series.map(\.name).formatted(.list(type: .and)),
            range: 0...ceiling,
            gridlinePositions: [],
            valueDescriptionProvider: series.first?.valueLabel ?? valueLabel
        )
    }

    private var lines: [AXDataSeriesDescriptor] {
        series.map { series in
            AXDataSeriesDescriptor(
                name: series.name,
                isContinuous: true,
                dataPoints: dataPoints(of: series.points)
            )
        }
    }

    /// With a point that has no value in every pause, so that the sound stops there as the drawn line does.
    private func dataPoints(of points: [TimelineChart.Point]) -> [AXDataPoint] {
        var dataPoints: [AXDataPoint] = []
        var previous: TimelineChart.Point?
        for run in points.unbrokenRuns {
            if let previous, let next = run.first {
                dataPoints.append(AXDataPoint(x: -(previous.age + next.age) / 2, y: nil))
            }
            dataPoints += run.map { AXDataPoint(x: -$0.age, y: $0.value) }
            previous = run.last
        }
        return dataPoints
    }
}
