import AppKit

/// Where First Mate can be found while it runs. There is no case for neither, because
/// nothing would be left to open its window with.
public enum Presence: String, CaseIterable {
    case dockAndMenuBar, menuBar, dock

    var title: String {
        switch self {
        case .dockAndMenuBar: "Dock and menu bar"
        case .menuBar: "Menu bar only"
        case .dock: "Dock only"
        }
    }

    var showsMenuBarItem: Bool { self != .dock }

    var activationPolicy: NSApplication.ActivationPolicy { self == .menuBar ? .accessory : .regular }
}
