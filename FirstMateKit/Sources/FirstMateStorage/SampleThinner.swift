import FirstMateReadings
import Foundation

/// Combines the samples of each slot of time into one. Samples must be added in the order they were taken.
struct SampleThinner {
    private struct Slot {
        let start: Date
        var count = 0
        /// Each sample's offset from `start`, summed. Its mean dates the combined sample.
        var totalOffset: TimeInterval = 0
        var series: [SeriesID: SeriesSummary] = [:]
        var totalsByApp: [AppIdentity: Double] = [:]
    }

    private let reading: ReadingID
    private let slotLength: TimeInterval
    private var slot: Slot?

    init(reading: ReadingID, slotLength: TimeInterval) {
        self.reading = reading
        self.slotLength = slotLength
    }

    var unfinished: ReadingSample? { slot.map(sample) }

    /// Returns the previous slot when this sample is the first of a new one.
    mutating func add(_ sample: ReadingSample) -> ReadingSample? {
        let start = Self.start(ofSlotAt: sample.date, length: slotLength)
        let finished = slot?.start == start ? nil : unfinished
        var current = slot.flatMap { $0.start == start ? $0 : nil } ?? Slot(start: start)
        // Leaves `current` as the only copy, so that changing it does not duplicate its dictionaries.
        slot = nil

        current.count += sample.count
        current.totalOffset += sample.date.timeIntervalSince(start) * Double(sample.count)
        for id in sample.series.keys {
            guard let summary = SeriesSummary(of: id, in: sample) else { continue }
            if current.series[id]?.add(summary) == nil { current.series[id] = summary }
        }
        for (app, figure) in sample.figuresByApp where figure != 0 {
            current.totalsByApp[app, default: 0] += figure * Double(sample.count)
        }
        slot = current
        return finished
    }

    static func start(ofSlotAt date: Date, length: TimeInterval) -> Date {
        Date(timeIntervalSince1970: (date.timeIntervalSince1970 / length).rounded(.down) * length)
    }

    private func sample(from slot: Slot) -> ReadingSample {
        let count = Double(slot.count)
        return ReadingSample(
            reading: reading,
            date: slot.start.addingTimeInterval(slot.totalOffset / count),
            series: slot.series.mapValues(\.average),
            figuresByApp: slot.totalsByApp.mapValues { $0 / count },
            count: slot.count,
            peaks: slot.series.mapValues { .init(value: $0.peak, date: $0.peakDate) }
        )
    }
}
