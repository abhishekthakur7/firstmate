import SwiftUI

extension TimelineChart {
    func mark(_ moment: Moment, in plot: TimelinePlot, context: GraphicsContext) {
        let x = plot.x(at: moment.age), frame = plot.frame
        let line = Path.line(from: CGPoint(x: x, y: frame.minY), to: CGPoint(x: x, y: frame.maxY))
        context.stroke(line, with: .color(theme.palette.tertiaryInk), lineWidth: 1)
        for (series, point) in points(at: moment).reversed() {
            let dot = Path.dot(at: plot.position(of: point), radius: dotRadius)
            context.stroke(dot, with: .color(theme.palette.page), lineWidth: 3)
            context.fill(dot, with: .color(series.color))
        }
    }

    func tip(for moment: Moment, in plot: TimelinePlot) -> some View {
        let x = plot.x(at: moment.age)
        let gap: CGFloat = 10
        let limit = plot.frame.maxX
        return ChartTip(title: moment.title, figures: points(at: moment).map { series, point in
            .init(name: series.name, value: (series.valueLabel ?? valueLabel)(point.value), color: series.color)
        })
        .visualEffect { tip, proxy in
            let width = proxy.size.width
            return tip.offset(x: x + gap + width > limit ? x - gap - width : x + gap)
        }
        .allowsHitTesting(false)
    }

    private func points(at moment: Moment) -> [(series: Series, point: Point)] {
        series.compactMap { series in
            series.points.first { $0.age == moment.age }.map { (series, $0) }
        }
    }
}
