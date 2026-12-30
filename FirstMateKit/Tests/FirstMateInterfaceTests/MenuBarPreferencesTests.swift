import Foundation
import Testing
@testable import FirstMateInterface

struct MenuBarPreferencesTests {
    @Test(arguments: [
        ("dockAndMenuBar", "numbers", "cpu,memory", nil, nil),
        ("dock", "icon", "", .outsideMenuBar, .outsideMenuBar),
        ("menuBar", "icon", "cpu,memory", nil, .iconOnly),
        ("menuBar", "graphs", "cpu", nil, .tooFewReadings),
        ("menuBar", "graphs", "", .noReadings, .tooFewReadings),
    ] as [(String, String, String, MenuBarPreferences.Obstacle?, MenuBarPreferences.Obstacle?)])
    func settingsWithoutEffectSayWhy(
        presence: String, display: String, readings: String,
        displayObstacle: MenuBarPreferences.Obstacle?, arrangementObstacle: MenuBarPreferences.Obstacle?
    ) throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        // Saved beforehand, because choosing a presence changes the Dock icon of the running process.
        defaults.set(presence, forKey: "presence")
        defaults.set(display, forKey: "menuBarDisplay")
        defaults.set(readings, forKey: "menuBarReadings")

        let preferences = MenuBarPreferences(defaults: defaults)

        #expect(preferences.displayObstacle == displayObstacle)
        #expect(preferences.arrangementObstacle == arrangementObstacle)
    }
}
