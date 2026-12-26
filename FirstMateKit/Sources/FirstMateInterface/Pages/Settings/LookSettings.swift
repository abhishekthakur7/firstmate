import FirstMateDesign
import SwiftUI

struct LookSettings: View {
    @Environment(\.theme) private var theme
    @Bindable var look: LookPreferences
    var asksAboutMotion = true

    var body: some View {
        SettingsGroup("Appearance", settings: themeAndAppearance + (asksAboutMotion ? [motion] : []))
    }

    private var themeAndAppearance: [SettingsGroup.Setting] {
        [
            .init(title: "Theme", symbol: "paintpalette", subject: .cpu) {
                ChoiceTiles(
                    selection: $look.themeID,
                    options: Themes.all.map { ($0.id, $0.name) }
                ) { id in
                    ThemeThumbnail(theme: Themes.theme(withID: id), scheme: look.appearance.colorScheme)
                }
            },
            .init(title: "Appearance", symbol: "sun.max", subject: .memory) {
                ChoiceTiles(
                    selection: $look.appearance,
                    options: Appearance.allCases.map { ($0, $0.title) }
                ) { appearance in
                    ThemeThumbnail(theme: look.theme, scheme: appearance.colorScheme)
                }
            },
        ]
    }

    private var motion: SettingsGroup.Setting {
        .init(title: "Reduce motion", symbol: "figure.walk.motion", subject: .energy) {
            HStack {
                Text("Biscuit sits still, and panels stop sliding.")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.secondaryInk)
                Spacer()
                Toggle("Reduce motion", isOn: $look.reducesMotion)
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .tint(theme.palette.action)
            }
        }
    }
}
