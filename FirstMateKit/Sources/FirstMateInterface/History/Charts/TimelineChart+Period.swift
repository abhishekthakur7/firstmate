import FirstMateDesign
import Foundation

extension TimelineChart {
    init(
        series: [Series],
        period: ChartPeriod,
        ceiling: Double,
        voice: Voice,
        valueLabel: @escaping (Double) -> String,
        marks: [Mark] = [],
        restingAge: TimeInterval? = nil,
        onPoint: ((TimeInterval?) -> Void)? = nil
    ) {
        self.init(
            series: series,
            span: period.span,
            ceiling: ceiling,
            timeMarks: period.timeMarks(in: voice),
            valueLabel: valueLabel,
            marks: marks,
            restingAge: restingAge,
            momentTitle: { period.name(of: period.end.addingTimeInterval(-$0), in: voice, joinedBy: " around ") },
            onPoint: onPoint
        )
    }
}
