import AppKit

/// What a double-click on a title bar does, as chosen in System Settings under Desktop & Dock.
enum TitleBarDoubleClick {
    /// Fill and Zoom alike, which are the same in a window without a maximum size.
    case enlarge
    case minimize, nothing

    static var chosen: Self {
        Self(setting: UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick"))
    }

    /// - Parameter setting: Nil until the user has changed it, when macOS enlarges the window.
    init(setting: String?) {
        self = switch setting {
        case "Minimize": .minimize
        case "None": .nothing
        default: .enlarge
        }
    }

    func perform(on window: NSWindow) {
        guard !window.styleMask.contains(.fullScreen) else { return }
        switch self {
        case .enlarge: window.toggleFill()
        case .minimize: window.performMiniaturize(nil)
        case .nothing: break
        }
    }
}
