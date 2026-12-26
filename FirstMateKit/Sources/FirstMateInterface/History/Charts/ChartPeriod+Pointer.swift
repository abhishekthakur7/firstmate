import FirstMateDesign
import FirstMateReadings
import Foundation

extension ChartPeriod {
    /// `nil` when no sample was taken near the pointer, as well as when there is no pointer.
    var pointedSample: ReadingSample? {
        guard let age = pointedAge.wrappedValue else { return nil }
        return samples.nearest(to: end.addingTimeInterval(-age), within: span * 0.04)
    }

    var withoutPointer: ChartPeriod {
        ChartPeriod(range: range, end: end, samples: samples)
    }

    func name(of moment: Date, in voice: Voice, joinedBy joint: String) -> String {
        guard range != .live else { return moment.formatted(date: .omitted, time: .standard) }
        let day = moment.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return day + voice.pick(plain: joint, terse: ", ") + moment.formatted(date: .omitted, time: .shortened)
    }
}
