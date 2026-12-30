import Foundation
import Testing
@testable import FirstMateReadings

struct AppRollupTests {
    @Test func helpersCountTowardOutermostApp() {
        let chrome = process(10, at: "/Applications/Chrome.app/Contents/MacOS/Chrome")
        let helper = process(
            11,
            at: "/Applications/Chrome.app/Contents/Frameworks/Helper.app/Contents/MacOS/Helper",
            responsible: 10
        )
        #expect(appNames(of: [chrome, helper]) == [10: "Chrome", 11: "Chrome"])
    }

    @Test func toolsCountTowardLaunchingApp() {
        let terminal = process(10, at: "/System/Applications/Utilities/Terminal.app/Contents/MacOS/Terminal")
        let shell = process(11, at: "/bin/zsh", responsible: 10)
        let git = process(12, at: "/Applications/Xcode.app/Contents/Developer/usr/bin/git", parent: 11, responsible: 10)
        #expect(appNames(of: [terminal, shell, git]) == [10: "Terminal", 11: "Terminal", 12: "Terminal"])
    }

    @Test func toolIsNotCountedTowardAppThatReusedItsTerminalsNumber() {
        let tool = process(11, at: "/opt/tool", responsible: 10, startedAt: 5)
        let app = process(10, at: "/Applications/Notes.app/Contents/MacOS/Notes", startedAt: 100)
        #expect(appNames(of: [tool, app]) == [10: "Notes", 11: "tool"])
    }

    @Test func otherUsersProcessesFollowCoalitionThenParent() {
        let terminal = process(10, at: "/Applications/Terminal.app/Contents/MacOS/Terminal", coalition: 1)
        let orphan = process(11, at: "/usr/bin/login", coalition: 1)
        let child = process(12, at: "/usr/bin/login", parent: 10)
        #expect(appNames(of: [orphan, child, terminal]) == [10: "Terminal", 11: "Terminal", 12: "Terminal"])
    }

    @Test func appInAnotherAppsCoalitionKeepsItsOwnName() {
        let host = process(10, at: "/Applications/Host.app/Contents/MacOS/Host", responsible: 10, coalition: 1)
        let guest = process(
            11,
            at: "/Users/me/Guest.app/Contents/MacOS/Guest",
            parent: 10,
            responsible: 11,
            coalition: 1
        )
        #expect(appNames(of: [host, guest]) == [10: "Host", 11: "Guest"])
    }

    @Test func onlySystemProgramsAreGroupedAsMacOS() {
        let processes = [
            process(0, at: ""),
            process(1, at: "/sbin/launchd"),
            process(10, at: "/System/Library/CoreServices/Dock.app/Contents/MacOS/Dock", parent: 1),
            process(11, at: "/opt/homebrew/bin/postgres", parent: 1),
            process(12, at: "/opt/homebrew/bin/postgres", parent: 11),
        ]
        #expect(appNames(of: processes) == [0: "macOS", 1: "macOS", 10: "macOS", 11: "postgres", 12: "postgres"])
    }

    @Test func processesResponsibleForEachOtherDoNotLoop() {
        let first = process(10, at: "/opt/first", responsible: 11)
        let second = process(11, at: "/opt/second", responsible: 10)
        #expect(Set(appNames(of: [first, second]).values).count == 1)
    }

    private func appNames(of processes: [ProcessRecord]) -> [Int32: String] {
        var rollup = AppRollup(processes)
        return Dictionary(uniqueKeysWithValues: processes.map { ($0.id.pid, rollup.owner(of: $0).name) })
    }
}
