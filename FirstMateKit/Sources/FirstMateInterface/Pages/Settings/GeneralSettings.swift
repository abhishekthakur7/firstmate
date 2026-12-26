import FirstMateDesign
import SwiftUI

struct GeneralSettings: View {
    @Environment(\.theme) private var theme
    @Environment(\.openWindow) private var openWindow
    let loginItem: LoginItemPreference

    var body: some View {
        let wording = LoginItemWording(voice: theme.voice)
        SettingsSection("General", symbol: "house", subject: .overview, lines: [
            .init(wording.title, note: wording.note(for: loginItem)) {
                LoginItemControl(preference: loginItem)
            },
            .init(
                "Welcome",
                note: theme.voice.pick(
                    plain: "The first few steps, from the beginning.",
                    terse: "Theme, permissions, menu bar and opening at login."
                )
            ) {
                Button("Show Welcome Again") { openWindow(id: OnboardingWindow.id) }
                    .buttonStyle(PillButtonStyle())
            },
        ])
    }
}
