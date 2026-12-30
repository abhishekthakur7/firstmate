import FirstMateDesign
import Testing
@testable import FirstMateInterface

struct QuitWordingTests {
    @Test(arguments: [
        (["Notes"], [], "1 app is paused: ", ["Notes"], "It will resume"),
        (["Safari", "Notes"], [], "2 apps are paused: ", ["Notes", "Safari"], "They will resume"),
        (["Safari"], ["Notes"], "2 apps are paused: ", ["Safari", "part of Notes"], "They will resume"),
        (["E", "D", "C", "B"], ["A"], "5 apps are paused: ", ["B", "C", "D", "2 more"], "They will resume"),
    ])
    func questionCountsPausedAppsAndNamesAFew(
        apps: [String], partialApps: [String], count: String, names: [String], consequence: String
    ) {
        let list = names.formatted(.list(type: .and))
        let plain = QuitWording(voice: .plain).explanation(resuming: apps, partsOf: partialApps)
        #expect(plain == "\(count)\(list). \(consequence) when First Mate quits.")
        let terse = QuitWording(voice: .terse).explanation(resuming: apps, partsOf: partialApps)
        let total = apps.count + partialApps.count
        #expect(terse == "\(total) paused \(total == 1 ? "app" : "apps") will resume: \(list).")
    }
}
