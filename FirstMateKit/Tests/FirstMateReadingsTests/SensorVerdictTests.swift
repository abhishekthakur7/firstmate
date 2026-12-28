import Foundation
import Testing
@testable import FirstMateReadings

struct SensorVerdictTests {
    @Test(arguments: [
        ([49.0], SensorVerdict.cool),
        ([50], .warm),
        ([94], .warm),
        ([95], .hot),
        // The average is 85, although the last reading is hot.
        ([80, 80, 80, 100], .warm),
        ([], .unknown),
    ])
    func verdictFollowsTheAverageRatherThanAShortBurst(celsius: [Double], expected: SensorVerdict) {
        let samples = celsius.map {
            ReadingSample(reading: SensorReading.id, date: .now, series: [.processorTemperature: $0], figuresByApp: [:])
        }
        #expect(SensorVerdict(isOverheating: false, recent: samples) == expected)
    }
}
