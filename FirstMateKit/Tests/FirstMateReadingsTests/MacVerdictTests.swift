import Testing
@testable import FirstMateReadings

@Suite struct MacVerdictTests {
    private let app = AppIdentity.application(bundlePath: "/Applications/App.app")

    @Test func aProblemOutranksWhatTheMacCopesWith() {
        let verdict = verdict(cpu: .overloaded(by: app), memory: .tight(nil))
        guard case .inTrouble(let concern) = verdict, case .processor = concern.cause else {
            Issue.record("Expected the processor to be the problem, not \(verdict)")
            return
        }
        #expect(concern.app == app)
    }

    @Test func runningOutOutranksBeingBusy() {
        let verdict = verdict(cpu: .overloaded(by: app), freeGigabytes: 5)
        guard case .inTrouble(let concern) = verdict, case .storage = concern.cause else {
            Issue.record("Expected storage to be the problem, not \(verdict)")
            return
        }
        #expect(concern.app == nil)
    }

    @Test func onlyHeatThatMacOSReportsIsAProblem() {
        guard case .inTrouble(let concern) = verdict(sensors: .overheating), case .heat = concern.cause else {
            Issue.record("Expected heat to be the problem")
            return
        }
        for sensors in [nil, SensorVerdict.unknown, .hot] {
            if case .steady = verdict(sensors: sensors) {} else { Issue.record("Heat took part in the verdict") }
        }
    }

    @Test func missingReadingsHoldBackGoodNewsButNotBad() {
        if case .gathering = verdict(cpu: nil) {} else { Issue.record("Called the Mac fine too early") }
        if case .inTrouble = verdict(cpu: nil, memory: .short(nil)) {} else { Issue.record("Held back a problem") }
    }

    @Test(arguments: [(120.0, true), (nil, false)])
    func roomIsOnlyClaimedWhenMacOSReportsIt(freeGigabytes: Double?, isConfirmed: Bool) {
        guard case .steady(let hasConfirmedRoom) = verdict(freeGigabytes: freeGigabytes) else {
            Issue.record("Expected a steady Mac")
            return
        }
        #expect(hasConfirmedRoom == isConfirmed)
    }

    private func verdict(
        cpu: CPUVerdict? = .steady,
        memory: MemoryVerdict = .comfortable,
        freeGigabytes: Double? = 120,
        sensors: SensorVerdict? = nil
    ) -> MacVerdict {
        let volume = freeGigabytes.map { Volume(id: "/", name: "Disk", total: 500e9, free: $0 * 1e9, purgeable: 0) }
        return MacVerdict(
            cpu: cpu,
            memory: memory,
            disk: DiskVerdict(startupVolume: volume, recent: []),
            gpu: nil,
            energy: nil,
            sensors: sensors
        )
    }
}
