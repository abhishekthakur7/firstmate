import Foundation
import Testing
@testable import FirstMateReadings

/// Each stretch of use lasts long enough to fill the half minute that verdicts are based on.
struct CPUVerdictTests {
    private static let app = AppIdentity.application(bundlePath: "/Applications/App.app")
    private static let other = AppIdentity.application(bundlePath: "/Applications/Other.app")

    @Test(arguments: [(89.0, CPUVerdict.steady), (90, .appWorkingHard(app))])
    func appWorksHardFromTheEnterLevel(percent: Double, expected: CPUVerdict) {
        #expect(CPUVerdict(recent: samples(app: [percent])) == expected)
    }

    @Test(arguments: [([95.0, 80], CPUVerdict.appWorkingHard(app)), ([95, 74], .steady), ([95, 60, 80], .steady)])
    func appWorksHardUntilItDropsBelowTheLeaveLevel(percents: [Double], expected: CPUVerdict) {
        #expect(CPUVerdict(recent: samples(app: percents)) == expected)
    }

    @Test(arguments: [([85.0, 75], CPUVerdict.overloaded(by: nil)), ([85, 69], .busy), ([75], .busy)])
    func totalLoadIsHeldTheSameWay(percents: [Double], expected: CPUVerdict) {
        #expect(CPUVerdict(recent: samples(load: percents)) == expected)
    }

    @Test func burstAtTheEdgeOfTheSamplesDoesNotCount() {
        var samples = samples(app: [80, 80])
        samples[0] = sample(at: 0, load: 0, apps: [Self.app: 300])
        #expect(CPUVerdict(recent: samples) == .steady)
    }

    @Test func appThatHoldsTheLevelIsNamedOverOneThatOnlyComesClose() {
        let samples = samples(app: [95, 80]).map {
            sample(at: $0.date.timeIntervalSince1970, load: 0, apps: $0.figuresByApp.merging([Self.other: 85]) { $1 })
        }
        #expect(CPUVerdict(recent: samples) == .appWorkingHard(Self.app))
    }

    private func samples(app percents: [Double]) -> [ReadingSample] {
        stretches(percents) { sample(at: $0, load: 0, apps: [Self.app: $1]) }
    }

    private func samples(load percents: [Double]) -> [ReadingSample] {
        stretches(percents) { sample(at: $0, load: $1, apps: [:]) }
    }

    private func stretches(_ values: [Double], sample: (TimeInterval, Double) -> ReadingSample) -> [ReadingSample] {
        values.flatMap { Array(repeating: $0, count: 10) }.enumerated().map { sample(Double($0) * 5, $1) }
    }

    private func sample(at seconds: TimeInterval, load: Double, apps: [AppIdentity: Double]) -> ReadingSample {
        ReadingSample(
            reading: CPUReading.id,
            date: Date(timeIntervalSince1970: seconds),
            series: [.cpuTotal: load],
            figuresByApp: apps
        )
    }
}
