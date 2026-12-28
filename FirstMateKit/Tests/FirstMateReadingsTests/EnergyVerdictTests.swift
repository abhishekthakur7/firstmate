import Foundation
import Testing
@testable import FirstMateReadings

struct EnergyVerdictTests {
    private static let app = AppIdentity.application(bundlePath: "/Applications/App.app")

    @Test(arguments: [
        (21.0, EnergyVerdict.Situation.onBattery(timeLeft: 600)),
        (20, .runningLow(timeLeft: 600)),
    ])
    func lowChargeIsAWarningOnlyWhileDraining(charge: Double, expectedWhileDraining: EnergyVerdict.Situation) {
        #expect(verdict(charge, .draining(timeLeft: 600)).situation == expectedWhileDraining)
        #expect(verdict(charge, .charging(timeToFull: nil)).situation == .charging(timeToFull: nil))
    }

    @Test(arguments: [
        (3.0, 5.0, Optional(app)),
        // Half of all the power, but too little to matter.
        (1, 1, nil),
        (3, 30, nil),
    ])
    func appStandsOutOnlyWithALargeShareOfRealPower(appWatts: Double, macOSWatts: Double, expected: AppIdentity?) {
        #expect(verdict(apps: [Self.app: appWatts, .macOS: macOSWatts]).leader?.app == expected)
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
