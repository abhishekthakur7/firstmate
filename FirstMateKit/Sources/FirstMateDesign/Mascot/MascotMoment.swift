import Foundation

/// Something that just happened between the user and the app. Biscuit answers it, then goes back to the state.
public nonisolated enum MascotMoment: Hashable, Sendable {
    case firstLaunch
    /// The user points at, or has clicked, the button that quits the app causing the trouble. Lasts until it has quit
    /// or they change their mind.
    case aboutToQuit
    /// The app that caused the trouble has quit.
    case quit(Date)
    case alertDismissed(Date)
}

nonisolated extension MascotMoment {
    var act: MascotAct {
        switch self {
        case .firstLaunch: .hello
        case .aboutToQuit: .ready
        case .quit: .state(.happy)
        case .alertDismissed: .salute
        }
    }

    /// Nil for a moment that lasts until it is withdrawn.
    var end: Date? {
        switch self {
        case .firstLaunch, .aboutToQuit: nil
        case .quit(let date): date + 9
        case .alertDismissed(let date): date + 4.6
        }
    }

    /// A current one with an end plays on until then, unless another with an end is
    /// requested.
    static func next(after current: MascotMoment?, requested: MascotMoment?, at date: Date) -> MascotMoment? {
        let requested = requested.flatMap { $0.isOver(at: date) ? nil : $0 }
        guard let current, current.end != nil, !current.isOver(at: date), requested?.end == nil else {
            return requested
        }
        return current
    }

    private func isOver(at date: Date) -> Bool {
        end.map { $0 <= date } ?? false
    }
}
