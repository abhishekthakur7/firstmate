/// Something the mascot can play: a state, or its answer to a ``MascotMoment``.
nonisolated enum MascotAct: Hashable, Sendable {
    case state(MascotState)
    /// A paw on the cheese, about to push.
    case ready
    /// A salute, before ducking below deck.
    case salute
    /// The boat sails in from the horizon.
    case hello

    var routine: MascotRoutine {
        switch self {
        case .state(.steady): .steady
        case .state(.busy): .busy
        case .state(.struggling): .struggling
        case .state(.hot): .hot
        case .state(.gathering): .gathering
        case .state(.asleep): .asleep
        case .state(.happy): .happy
        case .ready: .ready
        case .salute: .salute
        case .hello: .hello
        }
    }

    /// Where in the routine to start, and how long to blend out of the previous act, in seconds.
    ///
    /// `happy` opens with the cheese going overboard, which is skipped unless there was a cheese. A state that is
    /// returned to after a moment skips its arrival, because it was already under way.
    func entrance(after previous: MascotAct?) -> (start: Double, blend: Double) {
        switch (previous, self) {
        case (.state(.struggling), .state(.happy)), (.ready, .state(.happy)): (0.1, 0.3)
        case (_, .state(.happy)): (0.86, 0.3)
        case (.ready, .state), (.salute, .state): (routine.settledTime, 0.45)
        default: (0, 0.45)
        }
    }
}
