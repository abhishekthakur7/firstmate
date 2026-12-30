import FirstMateDesign
import SwiftUI

struct PresenceSettings: View {
    @Environment(\.theme) private var theme
    @Bindable var preferences: MenuBarPreferences

    var body: some View {
        SettingsSection(
            theme.voice.pick(plain: "Where to find it", terse: "Presence"), symbol: "dock.rectangle", subject: .cpu,
            lines: [
                .init(
                    "Show First Mate in",
                    note: theme.voice.pick(
                        plain: "If it is only in the Dock, closing the window quits First Mate.",
                        terse: "Without the menu bar item, First Mate quits when its window closes."
                    )
                ) {
                    ChoiceMenu(
                        "Show First Mate in",
                        selection: $preferences.presence,
                        options: Presence.allCases.map { ($0, $0.title) }
                    )
                },
            ]
        )
    }
}
