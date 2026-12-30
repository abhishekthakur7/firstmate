import SwiftUI

public struct TimelineChart: View {
    public struct Point {
        /// Seconds before the right edge of the chart.
        public let age: TimeInterval
        public let value: Double

        public init(age: TimeInterval, value: Double) {
            self.age = age
            self.value = value
        }
    }

    public struct Series: Identifiable {
        let name: String
        let remark: String
        let color: Color
        /// Oldest first.
        let points: [Point]
        /// Nil falls back on the chart's own `valueLabel`.
        let valueLabel: ((Double) -> String)?

        public var id: String { name }

        public init(name: String, remark: String, color: Color, points: [Point], valueLabel: ((Double) -> String)? = nil) {
            self.name = name
            self.remark = remark
            self.color = color
            self.points = points
            self.valueLabel = valueLabel
        }
    }

    public struct TimeMark {
        let age: TimeInterval
        let label: String

        public init(age: TimeInterval, label: String) {
            self.age = age
            self.label = label
        }
    }

    public struct Moment {
        /// Only points of exactly this age count as part of the moment.
        let age: TimeInterval
        let title: String

        public init(age: TimeInterval, title: String) {
            self.age = age
            self.title = title
        }
    }

    @Environment(\.theme) var theme
    @Environment(\.contentScale) private var scale
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiatesWithoutColor
    @Environment(\.chartTitle) private var title
    @State private var axisLabelWidth: CGFloat = 0
    let series: [Series]
    private let span: TimeInterval
    private let ceiling: Double
    private let timeMarks: [TimeMark]
    let valueLabel: (Double) -> String
    private let moment: Moment?
    private let onPoint: (TimeInterval?) -> Void

    /// - Parameters:
    ///   - timeMarks: Oldest first.
    ///   - onPoint: Called with the age under the pointer, and with nil once the pointer leaves the plot.
    public init(
        series: [Series],
        span: TimeInterval,
        ceiling: Double,
        timeMarks: [TimeMark],
        valueLabel: @escaping (Double) -> String,
        moment: Moment?,
        onPoint: @escaping (TimeInterval?) -> Void
    ) {
        self.series = series
        self.span = span
        self.ceiling = ceiling
        self.timeMarks = timeMarks
        self.valueLabel = valueLabel
        self.moment = moment
        self.onPoint = onPoint
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if scale == .full || series.count > 1 { legend }
            GeometryReader { proxy in
                let plot = TimelinePlot(frame: plotFrame(in: proxy.size), span: span, ceiling: ceiling)
                Canvas { context, size in
                    drawGrid(in: plot.frame, of: size, context: context)
                    for (index, series) in series.enumerated().reversed() {
                        context.drawTimeline(
                            series.points,
                            in: plot,
                            color: series.color,
                            isFilled: index == 0 || theme.chart.fillsSecondSeries,
                            isDashed: index > 0 && differentiatesWithoutColor,
                            lineWidth: theme.chart.lineWidth,
                            endDotRadius: dotRadius,
                            style: theme.chart
                        )
                    }
                    if let moment { mark(moment, in: plot, context: context) }
                }
                .overlay(alignment: .topLeading) {
                    if let moment { tip(for: moment, in: plot) }
                }
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let location): onPoint(plot.age(at: location))
                    case .ended: onPoint(nil)
                    }
                }
            }
            .frame(height: scale == .full ? theme.chart.height : 104)
            .background { axisLabelMeasure }
            .accessibilityElement()
            .accessibilityLabel(spokenTitle)
            .accessibilityValue(latestValues)
            .accessibilityChartDescriptor(TimelineChartDescriptor(
                title: spokenTitle, series: series, span: span, ceiling: ceiling, valueLabel: valueLabel
            ))
        }
    }

    private var spokenTitle: String { title ?? series.map(\.name).formatted(.list(type: .and)) }

    private var latestValues: String {
        series.compactMap { series in
            series.points.last.map { "\(series.name) \((series.valueLabel ?? valueLabel)($0.value))" }
        }
        .joined(separator: ", ")
    }

    var dotRadius: CGFloat { theme.chart.lineWidth * 1.8 }

    /// One line whatever the figures, so that the chart below stays in place.
    private var legend: some View {
        ViewThatFits(in: .horizontal) {
            if scale == .full { legend(showsRemarks: true) }
            legend(showsRemarks: false)
        }
        .lineLimit(1)
        .font(scale == .full ? theme.typography.label : theme.typography.caption)
    }

    private func legend(showsRemarks: Bool) -> some View {
        HStack(spacing: 14) {
            ForEach(Array(series.enumerated()), id: \.element.id) { index, series in
                HStack(spacing: 6) {
                    key(of: series, isDashed: index > 0)
                    Text(series.name).font(theme.typography.labelValue)
                    if showsRemarks {
                        Text(series.remark).foregroundStyle(theme.palette.secondaryInk)
                    }
                }
                .accessibilityElement()
                .accessibilityLabel(series.name)
                .accessibilityValue(series.remark)
            }
        }
    }

    /// A piece of the series' own line when lines are told apart by their dashes, and a dot otherwise.
    @ViewBuilder private func key(of series: Series, isDashed: Bool) -> some View {
        if differentiatesWithoutColor, self.series.count > 1 {
            Path.line(from: CGPoint(x: 1, y: 4), to: CGPoint(x: 17, y: 4))
                .stroke(series.color, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: isDashed ? [3, 4] : []))
                .frame(width: 18, height: 8)
        } else {
            Circle().fill(series.color).frame(width: 8, height: 8)
        }
    }

    private var gridFractions: [Double] {
        scale == .full ? theme.chart.gridFractions : [0, 0.5, 1]
    }

    /// Lays out every label of the value axis out of sight to find the widest.
    private var axisLabelMeasure: some View {
        ZStack {
            ForEach(gridFractions, id: \.self) { Text(valueLabel(ceiling * $0)) }
        }
        .font(theme.chart.labelFont)
        .fixedSize()
        .hidden()
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { axisLabelWidth = $0 }
    }

    private func plotFrame(in size: CGSize) -> CGRect {
        let axisWidth = max(42, axisLabelWidth + 8)
        let timeHeight: CGFloat = 22
        let margin: CGFloat = 6
        let isLeading = theme.chart.valueAxis == .leading
        return CGRect(
            x: isLeading ? axisWidth : 0,
            y: margin,
            width: size.width - axisWidth - (isLeading ? margin : 0),
            height: size.height - timeHeight - margin
        )
    }

    private func drawGrid(in plot: CGRect, of size: CGSize, context: GraphicsContext) {
        let style = theme.chart
        func label(_ string: String) -> Text {
            Text(string).font(style.labelFont).foregroundStyle(theme.palette.tertiaryInk)
        }
        func drawLine(from start: CGPoint, to end: CGPoint, dash: [CGFloat]) {
            context.stroke(
                .line(from: start, to: end),
                with: .color(theme.palette.line),
                style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: dash)
            )
        }

        for fraction in gridFractions {
            let y = plot.maxY - plot.height * fraction
            drawLine(from: CGPoint(x: plot.minX, y: y), to: CGPoint(x: plot.maxX, y: y), dash: fraction == 0 ? [] : style.gridDash)
            let isLeading = style.valueAxis == .leading
            context.draw(
                label(valueLabel(ceiling * fraction)),
                at: CGPoint(x: isLeading ? plot.minX - 8 : plot.maxX + 8, y: y),
                anchor: isLeading ? .trailing : .leading
            )
        }
        for mark in timeMarks {
            let fraction = 1 - mark.age / span
            let x = plot.minX + plot.width * fraction
            let isInner = fraction > 0 && fraction < 1
            if isInner, scale == .compact, !style.hasVerticalGrid { continue }
            if isInner && style.hasVerticalGrid {
                drawLine(from: CGPoint(x: x, y: plot.minY), to: CGPoint(x: x, y: plot.maxY), dash: [])
            }
            context.draw(
                label(mark.label),
                at: CGPoint(x: x, y: size.height),
                anchor: UnitPoint(x: isInner ? 0.5 : fraction, y: 1)
            )
        }
    }
}
