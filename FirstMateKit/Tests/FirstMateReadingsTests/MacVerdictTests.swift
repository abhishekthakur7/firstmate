import Testing
@testable import FirstMateReadings

struct MacVerdictTests {
    private static let app = AppIdentity.application(bundlePath: "/Applications/App.app")

    /// The processor is overloaded by the app in every case.
    @Test(arguments: [
        // Memory comes first in order of importance, but the Mac still copes with it.
        (MemoryVerdict.tight(nil), 120.0, CPUReading.id, Optional(app)),
        // The disk and the processor are both problems, and running out outranks being busy.
        (.comfortable, 5, DiskReading.id, nil),
    ])
    func mostUrgentConcernIsTheOneNamed(
        memory: MemoryVerdict,
        freeGigabytes: Double,
        expectedReading: ReadingID,
        expectedApp: AppIdentity?
    ) {
        let verdict = verdict(cpu: .overloaded(by: Self.app), memory: memory, freeGigabytes: freeGigabytes)
        guard case .inTrouble(let concern) = verdict else {
            Issue.record("Expected a problem, not \(verdict)")
            return
        }
        #expect(concern.reading == expectedReading)
        #expect(concern.app == expectedApp)
    }

    @Test func overheatingThatMacOSReportsIsAProblem() {
        guard case .inTrouble(let concern) = verdict(sensors: .overheating), case .heat = concern.cause else {
            Issue.record("Expected heat to be the problem")
            return
        }
    }

    @Test(arguments: [nil, SensorVerdict.unknown, .hot])
    func heatIsIgnoredUnlessMacOSReportsOverheating(sensors: SensorVerdict?) {
        if case .steady = verdict(sensors: sensors) {} else { Issue.record("Heat took part in the verdict") }
    }

    @Test func missingReadingHoldsBackOnlyGoodNews() {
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
