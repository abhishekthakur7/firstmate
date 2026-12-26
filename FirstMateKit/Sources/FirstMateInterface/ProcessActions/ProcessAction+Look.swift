import FirstMateReadings

extension ProcessAction {
    var title: String {
        switch self {
        case .quit: "Quit"
        case .forceQuit: "Force Quit"
        case .restart: "Restart"
        case .pause: "Pause"
        case .resume: "Resume"
        }
    }

    var symbol: String {
        switch self {
        case .quit: "xmark"
        case .forceQuit: "xmark.octagon"
        case .restart: "arrow.clockwise"
        case .pause: "pause"
        case .resume: "play"
        }
    }
}
