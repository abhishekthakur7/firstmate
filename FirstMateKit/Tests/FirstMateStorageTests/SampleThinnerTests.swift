import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateStorage

struct SampleThinnerTests {
    @Test func finishedSlotKeepsAveragesPeaksAndFiguresByApp() throws {
        var thinner = SampleThinner(reading: .test, slotLength: 120)
        // The highest value was read at 1230, which is also the mean of the three times.
        let peakDate = Date(timeIntervalSince1970: 1_230)
        #expect(thinner.add(.test(at: 1_200, value: 10, apps: [.macOS: 10])) == nil)
        #expect(thinner.add(.test(at: 1_230, value: 60, apps: [.macOS: 20, .editor: 30])) == nil)
        #expect(thinner.add(.test(at: 1_260, value: 20)) == nil)

        let finished = thinner.add(.test(at: 1_320, value: 0))
        let sample = try #require(finished)
        #expect(sample.date == peakDate)
        #expect(sample.series[.test] == 30)
        #expect(sample.peaks[.test] == .init(value: 60, date: peakDate))
        #expect(sample.figuresByApp == [.macOS: 10, .editor: 10])
        #expect(sample.count == 3)
        #expect(thinner.unfinished?.count == 1)
    }
}
