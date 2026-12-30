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
        #expect(SensorVerdict(isOverheating: false, isEstimate: false, recent: samples(celsius)) == expected)
    }

    @Test func estimateIsNeverHotUnlessMacOSReportsOverheating() {
        #expect(SensorVerdict(isOverheating: false, isEstimate: true, recent: samples([100])) == .warm)
        #expect(SensorVerdict(isOverheating: true, isEstimate: true, recent: samples([100])) == .overheating)
    }

    private func samples(_ celsius: [Double]) -> [ReadingSample] {
        celsius.map {
            ReadingSample(reading: SensorReading.id, date: .now, series: [.processorTemperature: $0], figuresByApp: [:])
        }
    }
}
