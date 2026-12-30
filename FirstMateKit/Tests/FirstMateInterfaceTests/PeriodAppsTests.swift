import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateInterface

struct PeriodAppsTests {
    @Test func appHasNoPointWhereSampleLacksIt() {
        let end = Date(timeIntervalSinceReferenceDate: 0)
        let figures: [(age: TimeInterval, byApp: [AppIdentity: Double])] = [
            (600, [.macOS: 5]), (300, [:]), (0, [.macOS: 0]),
        ]
        let samples = figures.map {
            ReadingSample(reading: CPUReading.id, date: end - $0.age, series: [:], figuresByApp: $0.byApp)
        }
        let apps = PeriodApps(in: ChartPeriod(range: .day, end: end, samples: samples), following: .macOS)
        #expect(apps.line?.points.map(\.age) == [600, 0])
    }
}
