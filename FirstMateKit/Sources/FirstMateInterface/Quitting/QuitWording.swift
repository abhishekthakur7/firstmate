import FirstMateDesign
import Foundation

struct QuitWording {
    private static let maximumNames = 4

    let voice: Voice

    var question: String { "Quit First Mate?" }

    /// - Parameter partialApps: Apps of which only some processes are paused.
    func explanation(resuming apps: [String], partsOf partialApps: [String]) -> String {
        let count = apps.count + partialApps.count
        let names = list(sorted(apps) + sorted(partialApps).map { "part of \($0)" })
        return voice.pick(
            plain: count == 1
                ? "1 app is paused: \(names). It will resume when First Mate quits."
                : "\(count) apps are paused: \(names). They will resume when First Mate quits.",
            terse: "\(count) paused \(count == 1 ? "app" : "apps") will resume: \(names)."
        )
    }

    private func sorted(_ names: [String]) -> [String] {
        names.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private func list(_ names: [String]) -> String {
        var names = names
        if names.count > Self.maximumNames {
            // The count takes the place of a name, so it always stands for at least two.
            let named = Self.maximumNames - 1
            names = names.prefix(named) + ["\(names.count - named) more"]
        }
        return names.formatted(.list(type: .and))
    }
}
