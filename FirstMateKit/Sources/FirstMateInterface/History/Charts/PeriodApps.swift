import FirstMateDesign
import FirstMateReadings
import Foundation

/// What the apps did over a period, worked out once for as long as a chart shows it.
struct PeriodApps {
    /// One app's own line.
    struct Line {
        let app: AppIdentity
        /// As in the ranking. Nil when some of the period's samples lack the app, because the ranking counts those as
        /// zero and the line leaves them out.
        let average: Double?
        /// Samples without the app get no point. Saved ones keep only the leading apps, so its absence from one does
        /// not mean that it used nothing.
        let points: [TimelineChart.Point]
        /// Points further apart than this have samples without the app between them. Nil on the live range, whose
        /// samples have every running app.
        let joinedWithin: TimeInterval?
    }

    let period: ChartPeriod
    let ranking: AppRanking
    let line: Line?

    /// - Parameter app: The app to draw a line for.
    init(in period: ChartPeriod, following app: AppIdentity?) {
        self.init(period: period, ranking: AppRanking(of: period.samples), app: app)
    }

    private init(period: ChartPeriod, ranking: AppRanking, app: AppIdentity?) {
        self.period = period
        self.ranking = ranking
        line = app.map { app in
            let points = period.samples.compactMap { sample in
                sample.figuresByApp[app].map {
                    TimelineChart.Point(age: period.end.timeIntervalSince(sample.date), value: $0)
                }
            }
            let average = ranking.entries.first { $0.app == app }?.average ?? 0
            return Line(
                app: app,
                average: points.count == period.samples.count ? average : nil,
                points: points,
                joinedWithin: period.range.span.map { HistoryDetail.finest(reaching: $0).slot * 1.5 }
            )
        }
    }

    /// The same period with another app's line.
    func following(_ app: AppIdentity?) -> PeriodApps {
        PeriodApps(period: period, ranking: ranking, app: app)
    }

    /// The newest saved sample is unfinished and still has every app, so an app found only there has not been saved
    /// among the leading ones.
    var hasLineToDraw: Bool {
        guard let oldest = line?.points.first, let newest = period.samples.last else { return false }
        return oldest.age > period.end.timeIntervalSince(newest.date)
    }
}
