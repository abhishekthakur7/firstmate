import AppKit
import FirstMateDesign
import Foundation
import Observation

@Observable
public final class LookPreferences {
    private static let themeKey = "theme"
    private static let appearanceKey = "appearance"
    private static let motionKey = "reduceMotion"
    private static let mascotKey = "mascot"

    private let defaults: UserDefaults

    var themeID: String {
        didSet { defaults.set(themeID, forKey: Self.themeKey) }
    }

    var appearance: Appearance {
        didSet {
            defaults.set(appearance.rawValue, forKey: Self.appearanceKey)
            applyAppearance()
        }
    }

    /// Applies in addition to the setting of macOS, which is honoured either way.
    var reducesMotion: Bool {
        didSet { defaults.set(reducesMotion, forKey: Self.motionKey) }
    }

    /// Set by the launch argument `-mascot`, to see a state without waiting for it to occur.
    let rehearsedMascotState: MascotState?

    var theme: any Theme { Themes.theme(withID: themeID) }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // The saved theme may be one that First Mate no longer has.
        themeID = Themes.theme(withID: defaults.string(forKey: Self.themeKey) ?? Themes.standard.id).id
        appearance = defaults.string(forKey: Self.appearanceKey).flatMap(Appearance.init) ?? .system
        reducesMotion = defaults.bool(forKey: Self.motionKey)
        rehearsedMascotState = defaults.string(forKey: Self.mascotKey).flatMap(MascotState.init)
    }

    /// Set on the application rather than on each view, so that windows, menus and glass all follow it.
    public func applyAppearance() {
        NSApplication.shared.appearance = appearance.applicationAppearance
    }
}
