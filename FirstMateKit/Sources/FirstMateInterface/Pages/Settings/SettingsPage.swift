import FirstMateDesign
import SwiftUI

extension Page {
    public static let settingsID = "settings"

    public static func settings(
        _ look: LookPreferences,
        menuBar: MenuBarPreferences,
        readingPages: [Page],
        loginItem: LoginItemPreference,
        readingRates: ReadingRatePreferences
    ) -> Page {
        Page(
            id: settingsID,
            look: PageLook(title: "Settings", symbol: "gearshape", subject: .app),
            subtitle: { $0.pick(plain: "Make it yours", terse: "Preferences") },
            placement: .footer,
            listsApps: false
        ) {
            SettingsPage(
                look: look, menuBar: menuBar, readingPages: readingPages, loginItem: loginItem,
                readingRates: readingRates
            )
        }
    }
}

struct SettingsPage: View {
    let look: LookPreferences
    let menuBar: MenuBarPreferences
    let readingPages: [Page]
    let loginItem: LoginItemPreference
    let readingRates: ReadingRatePreferences

    var body: some View {
        PageLayout {
            PageOpening(title: "Set it once, then forget about it.")
            SettingsColumns {
                GeneralSettings(loginItem: loginItem)
                LookSettings(look: look)
                PresenceSettings(preferences: menuBar)
                MenuBarSettings(preferences: menuBar, readingPages: readingPages)
            } trailing: {
                AlertSettings()
                HistorySettings()
                ReadingRateSettings(preferences: readingRates)
                PermissionSettings()
            }
        }
    }
}
