import SwiftUI

extension GraphicsContext {
    func drawTimeline(
        _ points: [TimelineChart.Point],
        joinedWithin distance: TimeInterval? = nil,
        in plot: TimelinePlot,
        color: Color,
        isFilled: Bool,
        isDashed: Bool = false,
        lineWidth: CGFloat,
        endDotRadius: CGFloat,
        style: ChartStyle
    ) {
        let runs = points.runs(joinedWithin: distance).map { $0.map(plot.position) }
        for run in runs {
            drawRun(
                run,
                in: plot.frame,
                color: color,
                isFilled: isFilled,
                isDashed: isDashed,
                lineWidth: lineWidth,
                style: style
            )
        }
        if let last = runs.last?.last { fill(.dot(at: last, radius: endDotRadius), with: .color(color)) }
    }

    /// Fills the space between a line and its peaks. A point without a peak of its own is its own peak.
    func fillPeaks(
        _ peaks: [TimelineChart.Point],
        above points: [TimelineChart.Point],
        joinedWithin distance: TimeInterval?,
        in plot: TimelinePlot,
        color: Color,
        style: ChartStyle
    ) {
        guard !peaks.isEmpty else { return }
        let peaksByAge = Dictionary(peaks.map { ($0.age, $0) }, uniquingKeysWith: { first, _ in first })
        for run in points.runs(joinedWithin: distance) {
            // Where both areas overlap, the even-odd rule leaves a hole, so only the difference is filled.
            let highest = run.map { plot.position(of: peaksByAge[$0.age] ?? $0) }
            var band = area(below: highest, in: plot.frame, style: style)
            band.addPath(area(below: run.map(plot.position), in: plot.frame, style: style))
            fill(band, with: .color(color.opacity(style.peakOpacity)), style: FillStyle(eoFill: true))
        }
    }

    private func line(through points: [CGPoint], style: ChartStyle) -> Path {
        style.isSmooth ? Path.smooth(through: points) : Path { $0.addLines(points) }
    }

    private func area(below points: [CGPoint], in frame: CGRect, style: ChartStyle) -> Path {
        guard let first = points.first, let last = points.last else { return Path() }
        var area = line(through: points, style: style)
        area.addLine(to: CGPoint(x: last.x, y: frame.maxY))
        area.addLine(to: CGPoint(x: first.x, y: frame.maxY))
        area.closeSubpath()
        return area
    }

    private func drawRun(
        _ points: [CGPoint],
        in frame: CGRect,
        color: Color,
        isFilled: Bool,
        isDashed: Bool,
        lineWidth: CGFloat,
        style: ChartStyle
    ) {
        if points.count == 1 { return fill(.dot(at: points[0], radius: lineWidth), with: .color(color)) }
        if isFilled {
            let colors = [color.opacity(style.fill.top), color.opacity(style.fill.bottom)]
            fill(area(below: points, in: frame, style: style), with: .linearGradient(
                Gradient(colors: colors),
                startPoint: CGPoint(x: 0, y: frame.minY),
                endPoint: CGPoint(x: 0, y: frame.maxY)
            ))
        }
        // The round caps take one line width out of every gap.
        let dash = isDashed ? [lineWidth * 2.5, lineWidth * 3] : []
        stroke(line(through: points, style: style), with: .color(color), style: StrokeStyle(
            lineWidth: lineWidth, lineCap: .round, lineJoin: .round, dash: dash
        ))
    }
}
