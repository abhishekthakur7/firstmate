/// Saves the paused processes, so that they can be resumed after First Mate crashes.
@MainActor
public protocol PauseJournal {
    func read() -> Set<ProcessIdentity>
    func write(_ paused: Set<ProcessIdentity>)
}
