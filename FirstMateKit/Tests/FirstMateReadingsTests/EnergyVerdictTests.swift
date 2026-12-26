import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct EnergyVerdictTests {
    @Test(arguments: [(21.0, false), (20.0, true)])
    func aLowChargeIsAWarningOnlyWhileDraining(charge: Double, isLow: Bool) {
        #expect(verdict(charge, .draining(timeLeft: 600)).situation
            == (isLow ? .runningLow(timeLeft: 600) : .onBattery(timeLeft: 600)))
        #expect(verdict(charge, .charging(timeToFull: nil)).situation == .charging(timeToFull: nil))
    }

    @Test func anAppStandsOutOnlyWithALargeShareOfRealPower() {
        let app = AppIdentity.application(bundlePath: "/Applications/App.app")
        #expect(verdict(apps: [app: 3, .macOS: 5]).leader?.app == app)
        #expect(verdict(apps: [app: 1, .macOS: 1]).leader == nil)
        #expect(verdict(apps: [app: 3, .macOS: 30]).leader == nil)
    }

    private func verdict(
        _ charge: Double = 50,
        _ activity: BatteryState.Activity = .full,
        apps: [AppIdentity: Double] = [:]
    ) -> EnergyVerdict {
        EnergyVerdict(
            battery: BatteryState(charge: charge, activity: activity, celsius: nil, health: nil),
            recent: [ReadingSample(reading: EnergyReading.id, date: .now, series: [:], figuresByApp: apps)]
        )
    }
}
