import FirstMateReadings
import Foundation
import Testing

@Test func nearestSampleIsFoundUnlessItIsTooFarAway() {
    func sample(at time: TimeInterval) -> ReadingSample {
        ReadingSample(reading: ReadingID("test"), date: Date(timeIntervalSince1970: time), series: [:], figuresByApp: [:])
    }
    let samples = [0, 10, 20, 500].map(sample)
    func nearest(to time: TimeInterval) -> TimeInterval? {
        samples.nearest(to: Date(timeIntervalSince1970: time), within: 30)?.date.timeIntervalSince1970
    }

    #expect(nearest(to: 14) == 10)
    #expect(nearest(to: 45) == 20)
    #expect(nearest(to: 200) == nil)
}
