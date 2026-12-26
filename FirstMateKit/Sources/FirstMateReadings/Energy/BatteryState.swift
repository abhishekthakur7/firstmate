import Foundation

public struct BatteryState: Equatable, Sendable {
    /// The times are macOS's estimates, and `nil` while it is still working them out.
    public enum Activity: Equatable, Sendable {
        case draining(timeLeft: TimeInterval?)
        case charging(timeToFull: TimeInterval?)
        case full
        /// Plugged in but not charging, either to protect the battery or because the adapter is too weak.
        case holding
    }

    /// Percent of the battery's current capacity.
    public let charge: Double
    public let activity: Activity
    public let celsius: Double?
    public let health: BatteryHealth?

    public init(charge: Double, activity: Activity, celsius: Double?, health: BatteryHealth?) {
        self.charge = charge
        self.activity = activity
        self.celsius = celsius
        self.health = health
    }
}
