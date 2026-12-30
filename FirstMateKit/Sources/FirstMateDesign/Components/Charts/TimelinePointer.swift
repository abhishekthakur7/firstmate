import SwiftUI

/// Follows the pointer over a chart and shows the figures of the moment under it. It is a view of its own so that
/// the chart is not drawn again each time the pointer moves.
struct TimelinePointer: View {
    @Environment(\.theme) private var theme
    @State private var pointedAge: TimeInterval?
    @State private var region = PointerRegion.Reference()
    let series: [TimelineChart.Series]
    let plot: TimelinePlot
    let dotRadius: CGFloat
    let valueLabel: (Double) -> String
    let restingAge: TimeInterval?
    let momentTitle: (TimeInterval) -> String
    let onPoint: (TimeInterval?) -> Void

    var body: some View {
        let age = shownAge
        Canvas { context, _ in
            if let age { drawCrosshair(at: age, context: context) }
        }
        .overlay(alignment: .topLeading) {
            if let age { tip(at: age) }
        }
        .background { PointerRegion(region) }
        .onContinuousHover { phase in
            switch phase {
            case .active(let location): point(at: plot.age(at: location).flatMap(nearestAge))
            case .ended: point(at: nil)
            }
        }
    }

    private var shownAge: TimeInterval? {
        guard region.containsPointer, let pointedAge else { return restingAge }
        // Looked up again among the present points, because each new one makes all the others older while the
        // pointer stays where it is.
        return nearestAge(to: pointedAge)
    }

    private func nearestAge(to age: TimeInterval) -> TimeInterval? {
        series.first?.points.nearest(to: age, within: plot.span * 0.04)?.age
    }

    private func point(at age: TimeInterval?) {
        guard age != pointedAge else { return }
        pointedAge = age
        onPoint(age)
    }

    private func drawCrosshair(at age: TimeInterval, context: GraphicsContext) {
        let x = plot.x(at: age), frame = plot.frame
        let line = Path.line(from: CGPoint(x: x, y: frame.minY), to: CGPoint(x: x, y: frame.maxY))
        context.stroke(line, with: .color(theme.palette.tertiaryInk), lineWidth: 1)
        for series in series.reversed() {
            guard let point = series.points.nearest(to: age, within: 0) else { continue }
            let dot = Path.dot(at: plot.position(of: point), radius: dotRadius)
            context.stroke(dot, with: .color(theme.palette.page), lineWidth: 3)
            context.fill(dot, with: .color(series.color))
        }
    }

    @ViewBuilder private func tip(at age: TimeInterval) -> some View {
        let figures = series.compactMap { figure(of: $0, at: age) }
        if !figures.isEmpty {
            let x = plot.x(at: age)
            let gap: CGFloat = 10
            let limit = plot.frame.maxX
            ChartTip(title: momentTitle(age), figures: figures)
                .visualEffect { tip, proxy in
                    let width = proxy.size.width
                    return tip.offset(x: x + gap + width > limit ? x - gap - width : x + gap)
                }
                .allowsHitTesting(false)
        }
    }

    private func figure(of series: TimelineChart.Series, at age: TimeInterval) -> ChartTip.Figure? {
        guard let point = series.points.nearest(to: age, within: 0) else { return nil }
        let label = series.valueLabel ?? valueLabel
        let value = label(point.value)
        let peak = series.peaks.nearest(to: age, within: 0).map { label($0.value) }
        return .init(name: series.name, value: value, peak: peak == value ? nil : peak, color: series.color)
    }
}
