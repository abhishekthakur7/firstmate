import Foundation
import Testing
@testable import FirstMateDesign

@MainActor
struct NearestPointTests {
    @Test(arguments: [(486, 500), (12, 10), (-5, 0), (200, nil)] as [(TimeInterval, TimeInterval?)])
    func nearestPointIsFoundUnlessTooFarAway(age: TimeInterval, expected: TimeInterval?) {
        let points = [500, 20, 10, 0].map { TimelineChart.Point(age: $0, value: 1) }
        #expect(points.nearest(to: age, within: 30)?.age == expected)
    }
}
