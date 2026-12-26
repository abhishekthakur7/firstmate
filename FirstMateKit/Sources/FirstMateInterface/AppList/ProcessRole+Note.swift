import FirstMateReadings

extension ProcessRole {
    var note: String {
        switch self {
        case .main: "The main window, menus and settings"
        case .content: "Shows a tab, window or extension"
        case .graphics: "Draws what you see"
        case .network: "Fetches pages and files"
        case .extensions: "Runs add-ons in the background"
        case .crashReporter: "Reports crashes"
        case .commandLine: "A tool this app started"
        }
    }
}
