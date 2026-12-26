import SwiftUI

public struct Sparkline: View {
    @Environment(\.theme) private var theme
    @Environment(\.contentScale) private var scale
    private let points: [TimelineChart.Point]
    private let span: TimeInterval
    private let ceiling: Double
    private let color: Color
    private var marksEnd = true

    /// - Parameter points: Oldest first.
    public init(points: [TimelineChart.Point], span: TimeInterval, ceiling: Double, color: Color) {
        self.points = points
        self.span = span
        self.ceiling = ceiling
        self.color = color
    }

    var withoutEndMark: Sparkline {
        var line = self
        line.marksEnd = false
        return line
    }

    public var body: some View {
        let lineWidth = scale == .full ? theme.chart.lineWidth : 1.5
        let radius = marksEnd ? lineWidth * 1.5 : 0
        Canvas { context, size in
            let margin = max(radius, lineWidth / 2)
            let frame = CGRect(x: 0, y: margin, width: size.width - radius, height: size.height - margin * 2)
            context.drawTimeline(
                points,
                in: TimelinePlot(frame: frame, span: span, ceiling: ceiling),
                color: color,
                isFilled: true,
                lineWidth: lineWidth,
                endDotRadius: radius,
                style: theme.chart
            )
        }
        .frame(minWidth: scale == .full ? 40 : 60, maxWidth: scale == .full ? 104 : 60)
        .frame(height: scale == .full ? 34 : 24)
        .accessibilityHidden(true)
    }
}
