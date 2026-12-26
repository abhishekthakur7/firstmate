import FirstMateDesign
import FirstMateReadings
import SwiftUI

/// Gives each app in a breakdown a colour of its own. The same set of apps gets the same colours
/// whichever is largest.
struct SegmentHues {
    private static let choices: [Subject] = [.network, .memory, .gpu, .energy, .sound, .projects, .sensors, .cpu]
    private var subjects: [AppIdentity: Subject] = [.macOS: .app]

    init(for apps: [AppIdentity]) {
        var available = Self.choices
        for app in apps.filter({ $0 != .macOS }).sorted(by: { $0.name < $1.name }) {
            if available.isEmpty { available = Self.choices }
            let preferred = app.name.unicodeScalars.reduce(0) { ($0 * 31 + Int($1.value)) % 9973 }
            subjects[app] = available.remove(at: preferred % available.count)
        }
    }

    func color(of app: AppIdentity, in palette: Palette) -> Color {
        palette.hue(of: subjects[app] ?? .app)
    }
}
