import Foundation
import Testing
@testable import FirstMateReadings

struct AppRankingAmountTests {
    private static let app = AppIdentity.application(bundlePath: "/Applications/Safari.app")

    /// The Mac's rate and amount, in samples that stand for three readings and one, each reading ten seconds long.
    private func estimate(macRate: Double) throws -> Double? {
        let samples = [(rate: macRate, count: 3), (rate: macRate * 5, count: 1)].map { rate, count in
            ReadingSample(
                reading: NetworkReading.id,
                date: .distantPast,
                series: [.networkDown: rate, .networkReceived: rate * 10],
                figuresByApp: [Self.app: 50],
                count: count
            )
        }
        let leader = try #require(AppRanking(of: samples).leader)
        return leader.estimatedAmount(
            rates: [SeriesSummary(of: .networkDown, in: samples)].compactMap(\.self),
            amounts: [SeriesSummary(of: .networkReceived, in: samples)].compactMap(\.self)
        )
    }

    @Test func amountIsAverageRateOverTheTimeTheReadingsCover() throws {
        #expect(try estimate(macRate: 100) == 50 * 40)
    }

    @Test func amountIsUnknownWhenTheMacMovedNothing() throws {
        #expect(try estimate(macRate: 0) == nil)
    }
}
