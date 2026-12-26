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
        .onAppear { examples = choices.examples() }
    }

    private var choices: MenuBarChoices { MenuBarChoices(preferences: preferences, pages: readingPages, theme: theme) }

    private var readings: SettingsSection.Line {
        .init(
            theme.voice.pick(plain: "Show these readings", terse: "Readings"),
            note: theme.voice.pick(plain: "Click one up there for the full story.", terse: "Click one to open its tab."),
            kind: .flags
        ) {
            choices.readings
        }
    }

    private var style: SettingsSection.Line {
        .init(
            "Style",
            note: theme.voice.pick(
                plain: "Mini graphs, numbers, compact or one icon.",
                terse: "The icon changes when a reading needs attention."
            ),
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
            )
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
            )
        ) {
            SegmentedChoice(selection: $preferences.arrangement, options: [
                .init(.together, title: "One item"),
                .init(.separate, title: "Separate"),
            ])
        }
    }
}
