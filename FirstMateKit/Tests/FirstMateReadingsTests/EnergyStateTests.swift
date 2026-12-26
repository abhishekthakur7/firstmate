import Foundation
import Testing
@testable import FirstMateReadings

@Suite struct EnergyStateTests {
    private let browser = process(10, at: "/Applications/Browser.app/Contents/MacOS/Browser")
    private let tab = process(11, at: "/Applications/Browser.app/Contents/Frameworks/Tab", responsible: 10)
    private let player = process(20, at: "/Applications/Player.app/Contents/MacOS/Player")
    private let soundService = process(30, at: "/usr/sbin/soundd")
    private let backupService = process(31, at: "/usr/libexec/backupd")

    @Test func theAppAnAssertionIsHeldForIsNamedAndNotItsHolder() {
        let blockers = reading(assertions: [
            SleepAssertion(holder: 30, beneficiary: 11, reason: .playingSound),
            SleepAssertion(holder: 20, beneficiary: 31, reason: nil),
            SleepAssertion(holder: 31, beneficiary: 99, reason: nil),
        ]).sleepBlockers
        #expect(blockers.map(\.app.name) == ["Browser", "Player", "macOS"])
        #expect(blockers.map(\.processes) == [[tab.id], [player.id], [backupService.id]])
    }

    @Test func anAppIsNamedOnceWithTheFirstReasonThatSaysSomething() {
        let blockers = reading(assertions: [
            SleepAssertion(holder: 20, beneficiary: nil, reason: .stated("Player")),
            SleepAssertion(holder: 20, beneficiary: nil, reason: .stated("Showing a film")),
            SleepAssertion(holder: 30, beneficiary: 20, reason: .playingSound),
        ]).sleepBlockers
        #expect(blockers.map(\.reason) == [.stated("Showing a film")])
    }

    @Test func anAppNapsWithItsMainProgramAndNotWithAHelper() {
        #expect(state(napping: [tab.id]) == nil)
        #expect(state(napping: [browser.id]) == .napping)
        let helper = ActionTarget(process: tab, of: tab.standaloneOwner)
        #expect(reading(napping: [tab.id]).state(of: helper) == .napping)
    }

    @Test func keepingTheMacAwakeMattersMoreThanNapping() {
        let assertion = SleepAssertion(holder: 11, beneficiary: nil, reason: nil)
        #expect(state(assertions: [assertion], napping: [browser.id]) == .preventingSleep)
    }

    @Test(arguments: [
        ("Playing audio", true),
        ("Backing up. Nearly done.", false),
        ("com.example.audio.context", false),
        ("THE TOOL IS PREVENTING SLEEP.", false),
        ("Electron", false),
    ])
    func onlyAReasonThatReadsAsWordsIsKept(text: String, isKept: Bool) {
        #expect(SleepReason(stated: text) == (isKept ? .stated(text) : nil))
    }

    private func state(assertions: [SleepAssertion] = [], napping: Set<ProcessIdentity>) -> EnergyState? {
        reading(assertions: assertions, napping: napping)
            .state(of: ActionTarget(app: browser.standaloneOwner, processes: [browser, tab]))
    }

    private func reading(assertions: [SleepAssertion] = [], napping: Set<ProcessIdentity> = []) -> EnergyReading {
        let census = AppCensus(date: .now, processes: [browser, tab, player, soundService, backupService])
        return EnergyReading(
            date: census.date, powerDraw: nil, source: nil, battery: nil,
            apps: census.usage(processes: [:], coalitions: [:]),
            sleepAssertions: assertions, nappingProcesses: napping
        )
    }
}
