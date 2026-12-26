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

    func samples(of reading: ReadingID, since date: Date) -> [ReadingSample] {
        samples[reading, default: []].filter { $0.date >= date }
    }
}
