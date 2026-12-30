import Foundation
import Testing
@testable import FirstMateDesign

@MainActor
struct JoinedRunsTests {
    @Test func pointsFurtherApartThanDistanceAreNotJoined() {
        let points = [900, 500, 400, 0].map { TimelineChart.Point(age: $0, value: 1) }
        #expect(points.runs(joinedWithin: 100).map { $0.map(\.age) } == [[900], [500, 400], [0]])
    }
}
