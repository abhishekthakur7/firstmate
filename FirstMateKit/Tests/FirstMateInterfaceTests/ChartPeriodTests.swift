import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateInterface

struct ChartPeriodTests {
    private let end = Date(timeIntervalSinceReferenceDate: 0)

    @Test func highestValueCountsPeakThatAveragingHides() {
        let samples = [sample(age: 300, value: 40, peak: 100), sample(value: 60)]
        let period = ChartPeriod(range: .day, end: end, samples: samples)
        #expect(period.highestValue(of: [.cpuTotal]) == 100)
    }

    private func sample(age: TimeInterval = 0, value: Double, peak: Double? = nil) -> ReadingSample {
        ReadingSample(
            reading: CPUReading.id, date: end - age, series: [.cpuTotal: value], figuresByApp: [:], count: 2,
            peaks: peak.map { [.cpuTotal: .init(value: $0, date: end)] } ?? [:]
        )
    }
}
