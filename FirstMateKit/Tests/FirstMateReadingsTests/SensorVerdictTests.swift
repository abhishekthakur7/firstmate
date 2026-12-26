import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct SensorVerdictTests {
    @Test(arguments: [
        ([49.0], SensorVerdict.cool),
        ([50], .warm),
        ([94], .warm),
        ([95], .hot),
        ([80, 80, 80, 100], .warm),
        ([], .unknown),
    ])
    func theVerdictFollowsTheAverageAndNotAShortBurst(celsius: [Double], expected: SensorVerdict) {
        let samples = celsius.map {
            ReadingSample(reading: SensorReading.id, date: .now, series: [.processorTemperature: $0], figuresByApp: [:])
        }
        #expect(SensorVerdict(isOverheating: false, recent: samples) == expected)
    }
}
