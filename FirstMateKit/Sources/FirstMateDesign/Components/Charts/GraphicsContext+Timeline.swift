import SwiftUI

extension GraphicsContext {
    func drawTimeline(
        _ points: [TimelineChart.Point],
        in plot: TimelinePlot,
        color: Color,
        isFilled: Bool,
        isDashed: Bool = false,
        lineWidth: CGFloat,
        endDotRadius: CGFloat,
        style: ChartStyle
    ) {
        let runs = points.unbrokenRuns.map { $0.map(plot.position) }
        for run in runs {
            drawRun(
                run, in: plot.frame, color: color, isFilled: isFilled, isDashed: isDashed, lineWidth: lineWidth, style: style
            )
        }
        if let last = runs.last?.last { fill(.dot(at: last, radius: endDotRadius), with: .color(color)) }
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
        guard let first = points.first, let last = points.last else { return }
        var line = style.isSmooth ? Path.smooth(through: points) : Path { $0.addLines(points) }

        // A round cap turns a line to itself into a dot, so a lone point still shows.
        if points.count == 1 { line = .line(from: first, to: first) }

        if isFilled {
            var area = line
            area.addLine(to: CGPoint(x: last.x, y: frame.maxY))
            area.addLine(to: CGPoint(x: first.x, y: frame.maxY))
            area.closeSubpath()
            let colors = [color.opacity(style.fill.top), color.opacity(style.fill.bottom)]
            fill(area, with: .linearGradient(
                Gradient(colors: colors),
                startPoint: CGPoint(x: 0, y: frame.minY),
                endPoint: CGPoint(x: 0, y: frame.maxY)
            ))
        }
        // The round caps take one line width out of every gap.
        let dash = isDashed ? [lineWidth * 2.5, lineWidth * 3] : []
        stroke(line, with: .color(color), style: StrokeStyle(
            lineWidth: lineWidth, lineCap: .round, lineJoin: .round, dash: dash
        ))
    }
}
