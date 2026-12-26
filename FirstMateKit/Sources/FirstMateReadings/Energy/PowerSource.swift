public enum PowerSource: Equatable, Sendable {
    case battery
    /// Rated watts, when the adapter reports them.
    case adapter(watts: Int?)
    case backupSupply
}
