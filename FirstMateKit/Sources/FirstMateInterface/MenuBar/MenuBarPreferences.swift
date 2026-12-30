import AppKit
import FirstMateDesign
import Foundation
import Observation

@Observable
public final class MenuBarPreferences {
    private enum Key {
        static let readings = "menuBarReadings"
        static let display = "menuBarDisplay"
        static let spacing = "menuBarSpacing"
        static let arrangement = "menuBarArrangement"
        static let presence = "presence"
    }

    /// Why a setting would change nothing in the menu bar at the moment.
    enum Obstacle {
        case outsideMenuBar, noReadings, iconOnly, tooFewReadings
    }

    static let spacings = 4.0...32.0
    /// Two readings at this spacing fit beside the notch. macOS silently hides an item that is too wide.
    private static let standardReadings = "cpu,memory"
    private static let standardSpacing = 10.0

    private let defaults: UserDefaults

    private var readings: Set<Page.ID> {
        didSet { defaults.set(readings.sorted().joined(separator: ","), forKey: Key.readings) }
    }

    var display: MenuBarDisplay {
        didSet { defaults.set(display.rawValue, forKey: Key.display) }
    }

    /// Points between one reading and the next.
    var spacing: Double {
        didSet { defaults.set(spacing, forKey: Key.spacing) }
    }

    var arrangement: MenuBarArrangement {
        didSet { defaults.set(arrangement.rawValue, forKey: Key.arrangement) }
    }

    var presence: Presence {
        didSet {
            defaults.set(presence.rawValue, forKey: Key.presence)
            applyPresence()
            // Hiding the Dock icon also takes the app out of the foreground, with the window in it.
            NSApplication.shared.activate()
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let readings = defaults.string(forKey: Key.readings) ?? Self.standardReadings
        self.readings = Set(readings.split(separator: ",").map(String.init))
        display = defaults.string(forKey: Key.display).flatMap(MenuBarDisplay.init) ?? .numbers
        let isSpaced = defaults.object(forKey: Key.spacing) != nil
        let spacing = isSpaced ? defaults.double(forKey: Key.spacing) : Self.standardSpacing
        self.spacing = min(max(spacing, Self.spacings.lowerBound), Self.spacings.upperBound)
        arrangement = defaults.string(forKey: Key.arrangement).flatMap(MenuBarArrangement.init) ?? .together
        presence = defaults.string(forKey: Key.presence).flatMap(Presence.init) ?? .dockAndMenuBar
    }

    /// Without its menu bar item, a closed window would leave First Mate running out of sight.
    public var quitsWithWindow: Bool { !presence.showsMenuBarItem }

    /// Shows or hides the Dock icon.
    public func applyPresence() {
        NSApplication.shared.setActivationPolicy(presence.activationPolicy)
    }

    /// Applies to every setting of the menu bar.
    var obstacle: Obstacle? { presence.showsMenuBarItem ? nil : .outsideMenuBar }

    var displayObstacle: Obstacle? { obstacle ?? (readings.isEmpty ? .noReadings : nil) }

    var arrangementObstacle: Obstacle? {
        obstacle ?? (display == .icon ? .iconOnly : readings.count < 2 ? .tooFewReadings : nil)
    }

    func shows(_ page: Page.ID) -> Bool { readings.contains(page) }

    func setShown(_ isShown: Bool, for page: Page.ID) {
        if isShown { readings.insert(page) } else { readings.remove(page) }
    }
}
