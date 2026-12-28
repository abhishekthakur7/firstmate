import FirstMateReadings
import Foundation

actor RecentHistory {
    private let span: TimeInterval
    private var samples: [ReadingID: [ReadingSample]] = [:]

    init(span: TimeInterval) {
        self.span = span
    }

    func record(_ sample: ReadingSample) {
        samples[sample.reading, default: []].append(sample)
        let oldest = sample.date.addingTimeInterval(-span)
        samples[sample.reading]?.removeAll { $0.date < oldest }
    }

    /// Puts saved samples, oldest first, before those already here, which are newer when opening was late.
    func restore(_ saved: [ReadingSample]) {
        for (reading, earlier) in Dictionary(grouping: saved, by: \.reading) {
            let held = samples[reading, default: []]
            let firstHeld = held.first?.date ?? .distantFuture
            samples[reading] = earlier.filter { $0.date < firstHeld } + held
        }
    }

    func samples(of reading: ReadingID, since date: Date) -> [ReadingSample] {
        samples[reading, default: []].filter { $0.date >= date }
    }
}
