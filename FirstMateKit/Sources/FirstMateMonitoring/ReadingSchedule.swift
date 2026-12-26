import FirstMateReadings

/// How often each group of readings is taken.
public struct ReadingSchedule: Equatable, Sendable {
    /// Temperatures change slowly, and servers rarely start or stop. Sensors take a multiple of the two
    /// seconds of activity, which shares its wake-ups.
    public static let standard = ReadingSchedule(activity: .seconds(2), sensors: .seconds(4), projects: .seconds(5))

    let activity: Duration
    let sensors: Duration
    let projects: Duration

    public init(activity: Duration, sensors: Duration, projects: Duration) {
        self.activity = activity
        self.sensors = sensors
        self.projects = projects
    }

    public func interval(of group: ReadingGroup) -> Duration {
        switch group {
        case .activity: activity
        case .sensors: sensors
        case .projects: projects
        }
    }
}
