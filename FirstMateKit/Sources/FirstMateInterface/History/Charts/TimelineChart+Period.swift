import FirstMateDesign

extension TimelineChart {
    init(series: [Series], period: ChartPeriod, ceiling: Double, voice: Voice, valueLabel: @escaping (Double) -> String) {
        self.init(
            series: series,
            span: period.span,
            ceiling: ceiling,
            timeMarks: period.timeMarks(in: voice),
            valueLabel: valueLabel,
            moment: period.pointedSample.map { sample in
                Moment(
                    age: period.end.timeIntervalSince(sample.date),
                    title: period.name(of: sample.date, in: voice, joinedBy: " at ")
                )
            },
            onPoint: { period.pointedAge.wrappedValue = $0 }
        )
    }
}
