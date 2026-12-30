import FirstMateDesign
import SwiftUI

struct MenuBarSettings: View {
    @Environment(\.theme) private var theme
    @Bindable var preferences: MenuBarPreferences
    let readingPages: [Page]
    @State private var examples: [MenuBarReading] = []

    var body: some View {
        SettingsSection("Menu bar", symbol: "menubar.rectangle", subject: .projects, lines: [
            readings, style, width, arrangement,
        ])
        .task(id: theme.id) { await choices.gatherExamples(into: $examples) }
    }

    private var choices: MenuBarChoices { MenuBarChoices(preferences: preferences, pages: readingPages, theme: theme) }

    private var readings: SettingsSection.Line {
        .init(
            theme.voice.pick(plain: "Show these readings", terse: "Readings"),
            note: theme.voice.pick(plain: "Click one up there for the full story.", terse: "Click one to open its tab."),
            obstacle: reason(for: preferences.obstacle),
            kind: .flags
        ) {
            choices.readings
        }
    }

    private var style: SettingsSection.Line {
        .init(
            "Style",
            note: theme.voice.pick(
                plain: "Just the cat shows no figures, but looks startled when a chosen reading needs attention.",
                terse: "The icon changes when a chosen reading needs attention."
            ),
            obstacle: reason(for: preferences.displayObstacle),
            kind: .pictures
        ) {
            choices.styles(examples: examples)
        }
    }

    private var width: SettingsSection.Line {
        .init(
            "Width",
            note: theme.voice.pick(
                plain: "How much room each reading gets. macOS hides an item that is too wide to fit.",
                terse: "Space given to each reading. macOS hides an item that does not fit."
            ),
            obstacle: reason(for: preferences.obstacle)
        ) {
            Slider(value: $preferences.spacing, in: MenuBarPreferences.spacings) {
                Text("Width")
            } minimumValueLabel: {
                Text("Narrow")
            } maximumValueLabel: {
                Text("Wide")
            }
            .labelsHidden()
            .font(theme.typography.caption)
            .foregroundStyle(theme.palette.secondaryInk)
            .tint(theme.palette.action)
            .frame(width: 210)
        }
    }

    private var arrangement: SettingsSection.Line {
        .init(
            theme.voice.pick(plain: "Together or apart", terse: "Arrangement"),
            note: theme.voice.pick(
                plain: "Apart, each reading gets a spot you can move.",
                terse: "Separate items can be moved on their own."
            ),
            obstacle: reason(for: preferences.arrangementObstacle)
        ) {
            SegmentedChoice(selection: $preferences.arrangement, options: [
                .init(.together, title: "One item"),
                .init(.separate, title: "Separate"),
            ])
        }
    }

    private func reason(for obstacle: MenuBarPreferences.Obstacle?) -> String? {
        switch obstacle {
        case nil: nil
        case .outsideMenuBar:
            theme.voice.pick(
                plain: "Only for when First Mate is in the menu bar.", terse: "Requires the menu bar item."
            )
        case .noReadings:
            theme.voice.pick(
                plain: "Without a reading to show, there is only the cat.", terse: "Without a reading, only the icon shows."
            )
        case .iconOnly:
            theme.voice.pick(
                plain: "The cat stands for every reading, so there is nothing to split.",
                terse: "The icon is always a single item."
            )
        case .tooFewReadings:
            theme.voice.pick(plain: "Show two readings or more to split them.", terse: "Requires two or more readings.")
        }
    }
}
