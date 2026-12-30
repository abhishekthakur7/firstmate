import FirstMateDesign
import FirstMateReadings

/// What a chart draws, and the axis it draws it on.
struct ChartFigures {
    let series: [TimelineChart.Series]
    let ceiling: Double
    let valueLabel: (Double) -> String
}

extension ChartFigures {
    init(_ line: PeriodApps.Line, as figure: AppFigure, voice: Voice) {
        let remark = line.average.map(figure.format).map { voice.pick(plain: "average \($0)", terse: "avg \($0)") }
        self.init(
            series: [
                TimelineChart.Series(
                    name: line.app.name,
                    remark: remark ?? "",
                    color: figure.color,
                    points: line.points,
                    joinedWithin: line.joinedWithin,
                    valueLabel: figure.format
                ),
            ],
            ceiling: figure.ceiling(line.points.map(\.value).max() ?? 0),
            valueLabel: figure.axisLabel
        )
    }
}
