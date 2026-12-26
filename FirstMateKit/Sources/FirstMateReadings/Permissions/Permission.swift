/// First Mate works without any of these, with the features below missing.
public enum Permission: Sendable {
    /// Shows alerts outside First Mate's window.
    case notifications
    /// Lets the volume of single apps be changed, which means passing their sound through First Mate.
    case audio
    /// Reveals the name of the Wi-Fi network.
    case location
}
