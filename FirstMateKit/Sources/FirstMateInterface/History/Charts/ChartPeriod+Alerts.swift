import FirstMateDesign
import FirstMateReadings
import Foundation

extension ChartPeriod {
    /// The age of the sample shown for a moment. Nil for a moment outside the period or without a sample around it.
    func sampleAge(at moment: Date) -> TimeInterval? {
        age(of: moment).flatMap(sample(around:)).map { end.timeIntervalSince($0.date) }
    }

    /// Nil for a moment outside the period.
    private func age(of moment: Date) -> TimeInterval? {
        let age = end.timeIntervalSince(moment)
        return (0...span).contains(age) ? age : nil
    }

    /// Oldest first, so that the newest is drawn on top.
    ///
    /// - Parameters:
    ///   - alerts: Newest first. Those from before the period are not looked at.
    ///   - focus: The alert about its app at its moment is drawn as chosen.
    func marks(
        for alerts: [RaisedAlert],
        about reading: ReadingID,
        choosing focus: ChartFocus,
        in voice: Voice,
        open: @escaping (RaisedAlert) -> Void
    ) -> [TimelineChart.Mark] {
        let wording = AlertWording(voice: voice)
        return alerts.prefix { end.timeIntervalSince($0.date) <= span }.reversed().compactMap { alert in
            guard alert.kind.reading == reading, let age = age(of: alert.date) else { return nil }
            return TimelineChart.Mark(
                id: alert.id,
                age: age,
                label: wording.summary(of: alert) + voice.pick(plain: " ", terse: ", ") + alert.date.timeText,
                isChosen: alert.date == focus.moment && alert.app == focus.app
            ) { open(alert) }
        }
    }
}
