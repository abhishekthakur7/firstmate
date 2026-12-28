import FirstMateReadings
import Foundation
import Testing

struct NearestSampleTests {
    @Test(arguments: [(14, 10), (45, 20), (200, nil)] as [(TimeInterval, TimeInterval?)])
    func nearestSampleIsFoundUnlessTooFarAway(time: TimeInterval, expected: TimeInterval?) {
        let samples = [0, 10, 20, 500].map { seconds in
            ReadingSample(
                reading: ReadingID("test"), date: Date(timeIntervalSince1970: seconds), series: [:], figuresByApp: [:]
            )
        }
        let nearest = samples.nearest(to: Date(timeIntervalSince1970: time), within: 30)
        #expect(nearest?.date.timeIntervalSince1970 == expected)
    }
}
