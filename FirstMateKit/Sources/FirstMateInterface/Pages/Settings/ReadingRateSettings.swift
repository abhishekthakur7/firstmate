import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct ReadingRateSettings: View {
    @Environment(\.theme) private var theme
    @Bindable var preferences: ReadingRatePreferences

    var body: some View {
        SettingsSection("Sample rate", symbol: "timer", subject: .app, lines: lines)
    }

    private var lines: [SettingsSection.Line] {
        let standard = SettingsSection.Line(
            "Default",
            note: preferences.usesStandardSchedule
                ? theme.voice.pick(
                    plain: "A fresh reading every 2 seconds. Sensors and projects take a little longer.",
                    terse: "Activity every 2 s, sensors every 4 s, projects every 5 s."
                )
                : "Off. Reading more often costs more energy."
        ) {
            Toggle("Default sample rate", isOn: $preferences.usesStandardSchedule)
                .toggleStyle(.switch)
                .labelsHidden()
                .tint(theme.palette.action)
        }
        guard !preferences.usesStandardSchedule else { return [standard] }
        return [standard] + ReadingGroup.allCases.map { group in
            .init(title(of: group), note: note(on: group)) {
                SegmentedChoice(
                    selection: Binding { preferences.rate(of: group) } set: { preferences.read(group, at: $0) },
                    options: ReadingRate.allCases.map { .init($0, title: $0.title) }
                )
            }
        }
    }

    private func title(of group: ReadingGroup) -> String {
        switch group {
        case .activity: "Activity"
        case .sensors: "Sensors"
        case .projects: "Projects"
        }
    }

    private func note(on group: ReadingGroup) -> String {
        switch group {
        case .activity: "CPU, memory, disk, network, GPU and energy."
        case .sensors: "Temperatures, fans, power and batteries."
        case .projects: "Local dev servers."
        }
    }
}
