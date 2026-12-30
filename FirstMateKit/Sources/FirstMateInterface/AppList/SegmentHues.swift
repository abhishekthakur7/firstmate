import FirstMateDesign
import FirstMateReadings
import SwiftUI

/// Gives each app in a breakdown a colour of its own. An app keeps its colour whichever others are
/// listed, unless one of them prefers the same.
struct SegmentHues {
    private static let choices: [Subject] = [.network, .memory, .gpu, .energy, .sound, .projects, .sensors, .cpu]
    private var subjects: [AppIdentity: Subject] = [.macOS: .app]

    init(for apps: [AppIdentity]) {
        var taken: Set<Subject> = [], outbid: [AppIdentity] = []
        for app in apps.filter({ $0 != .macOS }).sorted(by: { ($0.name, $0.path) < ($1.name, $1.path) }) {
            let preferred = Self.choices[Self.preference(of: app)]
            if taken.insert(preferred).inserted { subjects[app] = preferred } else { outbid.append(app) }
        }
        // Placed last, so that they never push out an app that has its preferred colour to itself.
        for app in outbid {
            let preference = Self.preference(of: app)
            let choices = Self.choices[preference...] + Self.choices[..<preference]
            let subject = choices.first { !taken.contains($0) } ?? Self.choices[preference]
            taken.insert(subject)
            subjects[app] = subject
        }
    }

    private static func preference(of app: AppIdentity) -> Int {
        app.name.unicodeScalars.reduce(0) { ($0 * 31 + Int($1.value)) % 9973 } % choices.count
    }

    func color(of app: AppIdentity, in palette: Palette) -> Color {
        palette.hue(of: subject(of: app))
    }

    func subject(of app: AppIdentity) -> Subject { subjects[app] ?? .app }
}
