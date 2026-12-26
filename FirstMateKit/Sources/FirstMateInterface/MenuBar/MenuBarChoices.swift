import FirstMateDesign
import SwiftUI

struct MenuBarChoices {
    let preferences: MenuBarPreferences
    let pages: [Page]
    let theme: any Theme

    var readings: FlagChoices {
        FlagChoices(pages.compactMap { page in
            page.glance.map { glance in
                .init(id: page.id, title: glance.label.name, symbol: page.look.symbol, isOn: Binding {
                    preferences.shows(page.id)
                } set: {
                    preferences.setShown($0, for: page.id)
                })
            }
        })
    }

    func styles(examples: [MenuBarReading]) -> PictureChoice {
        PictureChoice(
            selection: Binding {
                preferences.display.rawValue
            } set: { choice in
                preferences.display = MenuBarDisplay(rawValue: choice) ?? preferences.display
            },
            options: MenuBarDisplay.allCases.map { display in
                .init(
                    id: display.rawValue,
                    title: name(of: display),
                    picture: picture(of: examples, display: display, spacing: 8)
                )
            }
        )
    }

    /// Two readings for `styles(examples:)`. The caller holds on to them, because pictures that keep changing are
    /// hard to compare.
    func examples() -> [MenuBarReading] {
        pages.prefix(2).compactMap { $0.menuBarReading(in: theme.voice) }
    }

    var preview: Image {
        picture(
            of: pages.menuBarReadings(chosenIn: preferences, voice: theme.voice),
            display: preferences.display,
            spacing: preferences.spacing
        )
    }

    private func picture(of readings: [MenuBarReading], display: MenuBarDisplay, spacing: Double) -> Image {
        Image(nsImage: MenuBarPicture(
            readings: readings, display: display, spacing: spacing, style: theme.menuBar
        ).image)
    }

    private func name(of display: MenuBarDisplay) -> String {
        switch display {
        case .graphs: theme.voice.pick(plain: "Mini graphs", terse: "Graphs")
        case .numbers: "Numbers"
        case .compact: "Compact"
        case .icon: theme.voice.pick(plain: "Just the cat", terse: "Icon only")
        }
    }
}
