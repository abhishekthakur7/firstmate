import FirstMateMonitoring
import Foundation
import Testing
@testable import FirstMateInterface

struct ReadingRatePreferencesTests {
    @Test func chosenRatesApplyOnlyWhileStandardScheduleIsOff() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var followed: [ReadingSchedule] = []
        let preferences = ReadingRatePreferences(defaults: defaults) { followed.append($0) }
        // Groups without a chosen rate start at five seconds.
        let chosen = ReadingSchedule(activity: .seconds(1), sensors: .seconds(5), projects: .seconds(5))

        preferences.read(.activity, at: .everySecond)
        preferences.usesStandardSchedule = false
        #expect(followed == [.standard, chosen])
        #expect(ReadingRatePreferences.savedSchedule(in: defaults) == chosen)

        preferences.usesStandardSchedule = true
        #expect(ReadingRatePreferences.savedSchedule(in: defaults) == .standard)
    }
}
